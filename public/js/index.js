let products = []
let isAdmin = false
let editingId = null

const list = document.getElementById('productList')
const search = document.getElementById('search')
const supplier = document.getElementById('supplier')
const sort = document.getElementById('sort')
const modal = document.getElementById('productModal')
const form = document.getElementById('productForm')
const addButton = document.getElementById('addProduct')
const preview = document.getElementById('photoPreview')

function showMessage(text, type = 'info') {
    const message = document.getElementById('messageModal')
    const title = document.getElementById('messageTitle')
    const content = document.getElementById('messageText')
    const ok = document.getElementById('messageOk')
    const cancel = document.getElementById('messageCancel')

    const titles = {
        info: 'ℹ Информация',
        error: '❌ Ошибка',
        warning: '⚠ Предупреждение'
    }

    title.textContent = titles[type]
    content.textContent = text
    message.className = type

    cancel.hidden = type !== 'warning'
    ok.textContent = type === 'warning' ? 'Удалить' : 'ОК'

    return new Promise(resolve => {
        ok.onclick = () => {
            message.close()
            resolve(true)
        }

        cancel.onclick = () => {
            message.close()
            resolve(false)
        }

        message.oncancel = () => resolve(false)

        message.showModal()
    })
}

async function loadProducts() {
    try {
        const response = await fetch('/api/products')

        if (!response.ok) {
            throw new Error('Ошибка загрузки товаров')
        }

        products = await response.json()

        filterProducts()
    } catch (error) {
        list.textContent = 'Не удалось загрузить товары'
        showMessage('Не удалось загрузить товары. Обновите страницу.', 'error')
    }
}

async function init() {
    try {
        const response = await fetch('/api/user')

        if (!response.ok) {
            window.location.href = '/'
            return
        }

        const user = await response.json()

        document.getElementById('userName').textContent = user.full_name
        document.getElementById('userRole').textContent = user.role

        isAdmin = user.role === 'Администратор'

        await loadProducts()

        if (user.role !== 'Гость') {
            document.getElementById('filters').hidden = false

            const suppliers = [...new Set(products.map(item => item.supplier))]

            suppliers.forEach(name => {
                const option = document.createElement('option')
                option.value = name
                option.textContent = name
                supplier.appendChild(option)
            })

            search.addEventListener('input', filterProducts)
            supplier.addEventListener('change', filterProducts)
            sort.addEventListener('change', filterProducts)
        }

        if (isAdmin) {
            await loadAttributes()
            addButton.hidden = false
        }
    } catch (error) {
        showMessage('Ошибка загрузки данных. Обновите страницу.', 'error')
    }
}

function showProducts(items) {
    list.innerHTML = ''

    document.getElementById('count').textContent =
        `Показано товаров: ${items.length} из ${products.length}`

    if (items.length === 0) {
        list.textContent = 'Товары не найдены'
        return
    }

    items.forEach(product => {
        const card = document.createElement('div')
        card.className = 'product'

        if (product.stock_quantity === 0) {
            card.classList.add('out-of-stock')
        } else if (product.discount > 15) {
            card.classList.add('big-discount')
        }

        const image = document.createElement('img')
        image.src = '/images/' + (product.photo || 'picture.png')
        image.alt = product.name

        image.onerror = () => {
            image.onerror = null
            image.src = '/images/picture.png'
        }

        const info = document.createElement('div')
        info.className = 'product-info'

        const title = document.createElement('h3')
        title.textContent = product.category + ' | ' + product.name
        info.appendChild(title)

        function addInfo(label, value) {
            const line = document.createElement('p')
            line.textContent = label + ': ' + value
            info.appendChild(line)
        }

        addInfo('Артикул', product.article)
        addInfo('Описание', product.description || 'Нет описания')
        addInfo('Производитель', product.manufacturer)
        addInfo('Поставщик', product.supplier)
        addInfo('Единица измерения', product.unit)
        addInfo('Количество на складе', product.stock_quantity)

        const price = Number(product.price)
        const finalPrice = price * (100 - product.discount) / 100

        const priceLine = document.createElement('p')
        priceLine.textContent = 'Цена: '

        if (product.discount > 0) {
            const oldPrice = document.createElement('span')
            oldPrice.className = 'old-price'
            oldPrice.textContent = price.toFixed(2) + ' ₽'
            priceLine.appendChild(oldPrice)
        }

        const newPrice = document.createElement('span')
        newPrice.className = 'new-price'
        newPrice.textContent = finalPrice.toFixed(2) + ' ₽'

        priceLine.appendChild(newPrice)
        info.appendChild(priceLine)

        const discount = document.createElement('div')
        discount.className = 'discount'
        discount.textContent = product.discount + '%'

        card.append(image, info, discount)

        if (isAdmin) {
            const actions = document.createElement('div')
            actions.className = 'product-actions'

            const editButton = document.createElement('button')
            editButton.textContent = 'Редактировать'
            editButton.onclick = () => openForm(product.id)

            const deleteButton = document.createElement('button')
            deleteButton.textContent = 'Удалить'
            deleteButton.className = 'delete-btn'
            deleteButton.onclick = () => deleteProduct(product.id)

            actions.append(editButton, deleteButton)
            card.appendChild(actions)

            info.style.cursor = 'pointer'
            info.onclick = () => openForm(product.id)
        }

        list.appendChild(card)
    })
}

function filterProducts() {
    const words = search.value.toLowerCase().trim().split(/\s+/)

    let result = products.filter(product => {
        const text = [
            product.name,
            product.article,
            product.description,
            product.category,
            product.manufacturer,
            product.supplier,
            product.unit,
            product.photo
        ].join(' ').toLowerCase()

        const matchesSearch = words.every(word => text.includes(word))

        const matchesSupplier =
            supplier.value === '' || product.supplier === supplier.value

        return matchesSearch && matchesSupplier
    })

    if (sort.value === 'asc') {
        result.sort((a, b) => a.stock_quantity - b.stock_quantity)
    }

    if (sort.value === 'desc') {
        result.sort((a, b) => b.stock_quantity - a.stock_quantity)
    }

    showProducts(result)
}

async function loadAttributes() {
    const response = await fetch('/api/attributes')

    if (!response.ok) {
        throw new Error('Ошибка загрузки справочников')
    }

    const data = await response.json()

    fillSelect('category_id', data.categories)
    fillSelect('manufacturer_id', data.manufacturers)
    fillSelect('supplier_id', data.suppliers)
}

function fillSelect(name, items) {
    const select = form.elements[name]
    select.innerHTML = ''

    items.forEach(item => {
        const option = document.createElement('option')
        option.value = item.id
        option.textContent = item.name
        select.appendChild(option)
    })
}

async function openForm(id = null) {
    if (!isAdmin || modal.open) return

    editingId = id
    form.reset()

    preview.src = '/images/picture.png'

    document.getElementById('idBlock').hidden = !id

    document.getElementById('formTitle').textContent =
        id ? 'Редактирование товара' : 'Добавление товара'

    modal.showModal()

    if (id) {
        const saveButton = form.querySelector('button[type="submit"]')
        saveButton.disabled = true

        try {
            const response = await fetch('/api/products/' + id)

            if (!response.ok) {
                throw new Error('Товар не найден')
            }

            const product = await response.json()

            if (!modal.open || editingId !== id) return

            document.getElementById('productId').value = product.id

            const fields = [
                'article',
                'name',
                'category_id',
                'manufacturer_id',
                'supplier_id',
                'price',
                'unit',
                'stock_quantity',
                'discount',
                'description'
            ]

            fields.forEach(field => {
                form.elements[field].value = product[field] ?? ''
            })

            preview.src = '/images/' + (product.photo || 'picture.png')
        } catch (error) {
            if (editingId === id) {
                modal.close()
                showMessage('Не удалось загрузить данные товара. Повторите попытку.', 'error')
            }
        } finally {
            if (editingId === id) {
                saveButton.disabled = false
            }
        }
    } else {
        form.querySelector('button[type="submit"]').disabled = false
    }
}

form.addEventListener('submit', async event => {
    event.preventDefault()

    const data = new FormData(form)

    const url = editingId
        ? '/api/products/' + editingId
        : '/api/products'

    const method = editingId ? 'PUT' : 'POST'

    const saveButton = form.querySelector('button[type="submit"]')
    saveButton.disabled = true

    try {
        const response = await fetch(url, {
            method,
            body: data
        })

        const result = await response.json()

        if (!response.ok) {
            showMessage(result.error, 'error')
            return
        }

        modal.close()

        await showMessage(editingId ? 'Товар изменён' : 'Товар добавлен')

        await loadProducts()
    } catch (error) {
        showMessage('Проверьте введённые данные и повторите сохранение.', 'error')
    } finally {
        saveButton.disabled = false
    }
})

async function deleteProduct(id) {
    const confirmed = await showMessage(
        'Вы действительно хотите удалить товар? Это действие нельзя отменить.',
        'warning'
    )

    if (!confirmed) {
        return
    }

    try {
        const response = await fetch('/api/products/' + id, {
            method: 'DELETE'
        })

        const result = await response.json()

        if (!response.ok) {
            showMessage(result.error, 'error')
            return
        }

        await showMessage('Товар успешно удалён')

        await loadProducts()
    } catch (error) {
        showMessage('Не удалось удалить товар. Повторите попытку.', 'error')
    }
}

form.elements.photo.addEventListener('change', event => {
    const file = event.target.files[0]

    if (file) {
        preview.src = URL.createObjectURL(file)
    }
})

addButton.onclick = () => openForm()

document.getElementById('cancelBtn').onclick = () => {
    modal.close()
}

init()