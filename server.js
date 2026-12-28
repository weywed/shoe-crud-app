const express = require('express')
const session = require('express-session')
const bcrypt = require('bcryptjs')
const path = require('path')
const pool = require('./db')
const { getProducts } = require('./queries')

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

app.get('/logout', (req, res) => {
    req.session.destroy(() => {
        res.redirect('/')
    })
})

app.listen(port, '127.0.0.1', () => {
    console.log(`Сервер запущен: http://127.0.0.1:${port}`)
})