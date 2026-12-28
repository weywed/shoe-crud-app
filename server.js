const express = require('express')
const session = require('express-session')
const bcrypt = require('bcryptjs')
const path = require('path')
const pool = require('./db')
const multer = require('multer')
const sharp = require('sharp')
const fs = require('fs/promises')
const { randomUUID } = require('crypto')

const {
    getProducts,
    getProductById,
    getAttributes,
    createProduct,
    updateProduct,
    deleteProduct
} = require('./queries')

const app = express()
const port = process.env.PORT || 5000

app.use(express.json())
app.use(express.urlencoded({ extended: true }))

app.use(session({
    secret: process.env.SESSION_SECRET,
    resave: false,
    saveUninitialized: false
}))

app.use('/css', express.static(path.join(__dirname, 'public/css')))
app.use('/images', express.static(path.join(__dirname, 'public/images')))

app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'login.html'))
})

app.post('/login', async (req, res) => {
    const { login, password } = req.body

    try {
        const result = await pool.query(`
            SELECT users.id, users.full_name,
                   users.password_hash, roles.name AS role
            FROM users
            JOIN roles ON users.role_id = roles.id
            WHERE users.login = $1
        `, [login])

        const user = result.rows[0]

        if (!user || !await bcrypt.compare(password, user.password_hash)) {
            return res.redirect('/?error=1')
        }

        req.session.user = {
            id: user.id,
            full_name: user.full_name,
            role: user.role
        }

        res.redirect('/products')
    } catch (error) {
        console.error(error)
        res.status(500).send('Ошибка подключения к базе данных')
    }
})

app.get('/guest', (req, res) => {
    req.session.user = {
        full_name: 'Гость',
        role: 'Гость'
    }

    res.redirect('/products')
})

app.use('/js', express.static(path.join(__dirname, 'public/js')))

app.get('/products', (req, res) => {
    if (!req.session.user) {
        return res.redirect('/')
    }

    res.sendFile(path.join(__dirname, 'public', 'index.html'))
})

app.get('/api/user', (req, res) => {
    if (!req.session.user) {
        return res.status(401).json({ error: 'Необходим вход' })
    }

    res.json(req.session.user)
})

app.get('/api/products', async (req, res) => {
    if (!req.session.user) {
        return res.status(401).json({ error: 'Необходим вход' })
    }

    try {
        const products = await getProducts()
        res.json(products)
    } catch (error) {
        console.error(error)
        res.status(500).json({ error: 'Ошибка загрузки товаров' })
    }
})

function checkAdmin(req, res, next) {
    if (!req.session.user) {
        return res.status(401).json({
            error: 'Необходимо войти в систему'
        })
    }

    if (req.session.user.role !== 'Администратор') {
        return res.status(403).json({
            error: 'Недостаточно прав'
        })
    }

    next()
}

const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fileSize: 5 * 1024 * 1024
    }
})

async function savePhoto(file) {
    const filename = randomUUID() + '.jpg'
    const filepath = path.join(__dirname, 'public/images', filename)

    await sharp(file.buffer)
        .rotate()
        .resize(300, 200, {
            fit: 'inside',
            withoutEnlargement: true
        })
        .jpeg()
        .toFile(filepath)

    return filename
}

function validateProduct(data) {
    if (!data.name?.trim() || !data.article?.trim() ||
        !data.unit?.trim() || !data.category_id ||
        !data.manufacturer_id || !data.supplier_id) {
        return 'Заполните обязательные поля'
    }

    if (!data.price?.trim() ||
        !Number.isFinite(Number(data.price)) ||
        Number(data.price) < 0) {
        return 'Введите корректную цену'
    }

    if (!data.stock_quantity?.trim() ||
        !Number.isInteger(Number(data.stock_quantity)) ||
        Number(data.stock_quantity) < 0) {
        return 'Введите целое неотрицательное количество'
    }

    if (!data.discount?.trim() ||
        !Number.isInteger(Number(data.discount)) ||
        Number(data.discount) < 0 ||
        Number(data.discount) > 100) {
        return 'Скидка должна быть от 0 до 100%'
    }

    return null
}

app.get('/api/attributes', checkAdmin, async (req, res) => {
    try {
        const attributes = await getAttributes()
        res.json(attributes)
    } catch (error) {
        console.error(error)
        res.status(500).json({
            error: 'Ошибка загрузки справочников'
        })
    }
})

app.get('/api/products/:id', checkAdmin, async (req, res) => {
    try {
        const product = await getProductById(req.params.id)

        if (!product) {
            return res.status(404).json({
                error: 'Товар не найден'
            })
        }

        res.json(product)
    } catch (error) {
        console.error(error)
        res.status(500).json({
            error: 'Ошибка получения товара'
        })
    }
})

async function removePhoto(filename) {
    if (!filename || filename === 'picture.png') return
    if (path.basename(filename) !== filename) return

    const result = await pool.query(
        'SELECT id FROM products WHERE photo = $1',
        [filename]
    )

    if (result.rows.length > 0) return

    const filepath = path.join(__dirname, 'public/images', filename)

    try {
        await fs.unlink(filepath)
    } catch (error) {
        if (error.code !== 'ENOENT') {
            console.error(error)
        }
    }
}

app.post('/api/products', checkAdmin, upload.single('photo'), async (req, res) => {
    let photo = null

    try {
        const error = validateProduct(req.body)

        if (error) {
            return res.status(400).json({ error })
        }

        if (req.file) {
            photo = await savePhoto(req.file)
        }

        const product = await createProduct({
            ...req.body,
            photo
        })

        res.status(201).json(product)
    } catch (error) {
        console.error(error)

        if (photo) {
            await removePhoto(photo).catch(console.error)
        }

        if (error.code === '23505') {
            return res.status(400).json({
                error: 'Товар с таким артикулом уже существует'
            })
        }

        res.status(400).json({
            error: 'Не удалось добавить товар. Проверьте данные и фотографию'
        })
    }
})

app.put('/api/products/:id', checkAdmin, upload.single('photo'), async (req, res) => {
    let newPhoto = null

    try {
        const id = req.params.id
        const product = await getProductById(id)

        if (!product) {
            return res.status(404).json({
                error: 'Товар не найден'
            })
        }

        const error = validateProduct(req.body)

        if (error) {
            return res.status(400).json({ error })
        }

        if (req.file) {
            newPhoto = await savePhoto(req.file)
        }

        const updated = await updateProduct(id, {
            ...req.body,
            photo: newPhoto || product.photo
        })

        if (!updated) {
            if (newPhoto) {
                await removePhoto(newPhoto).catch(console.error)
            }

            return res.status(404).json({
                error: 'Товар не найден'
            })
        }

        if (newPhoto && product.photo) {
            await removePhoto(product.photo).catch(console.error)
        }

        res.json(updated)
    } catch (error) {
        console.error(error)

        if (newPhoto) {
            await removePhoto(newPhoto).catch(console.error)
        }

        if (error.code === '23505') {
            return res.status(400).json({
                error: 'Этот артикул уже используется'
            })
        }

        res.status(400).json({
            error: 'Не удалось изменить товар. Проверьте введённые данные'
        })
    }
})

app.delete('/api/products/:id', checkAdmin, async (req, res) => {
    try {
        const id = req.params.id
        const product = await getProductById(id)

        if (!product) {
            return res.status(404).json({
                error: 'Товар не найден'
            })
        }

        const deleted = await deleteProduct(id)

        if (!deleted) {
            return res.status(409).json({
                error: 'Нельзя удалить товар, который входит в заказ или имеет заказанные дополнительные товары'
            })
        }

        await removePhoto(deleted.photo).catch(console.error)

        res.json({
            message: 'Товар успешно удалён'
        })
    } catch (error) {
        console.error(error)

        if (error.code === '23503') {
            return res.status(409).json({
                error: 'Товар используется в заказе'
            })
        }

        res.status(500).json({
            error: 'Ошибка удаления товара'
        })
    }
})

app.use((error, req, res, next) => {
    if (error instanceof multer.MulterError) {
        return res.status(400).json({
            error: 'Ошибка загрузки фотографии. Максимальный размер файла — 5 МБ'
        })
    }

    console.error(error)

    res.status(500).json({
        error: 'Внутренняя ошибка сервера'
    })
})

app.get('/logout', (req, res) => {
    req.session.destroy(() => {
        res.redirect('/')
    })
})

app.listen(port, '127.0.0.1', () => {
    console.log(`Сервер запущен: http://127.0.0.1:${port}`)
})