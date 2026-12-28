let products = []

const list = document.getElementById('productList')
const search = document.getElementById('search')
const supplier = document.getElementById('supplier')
const sort = document.getElementById('sort')

async function loadProducts() {
    try {
        const userResponse = await fetch('/api/user')

        if (!userResponse.ok) {
            window.location.href = '/'
            return
        }

        const user = await userResponse.json()

        document.getElementById('userName').textContent = user.full_name
        document.getElementById('userRole').textContent = user.role

        const response = await fetch('/api/products')

        if (!response.ok) {
            throw new Error('Ошибка загрузки')
        }

        products = await response.json()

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

        showProducts(products)
    } catch (error) {
        list.textContent = 'Не удалось загрузить товары. Обновите страницу.'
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

loadProducts()