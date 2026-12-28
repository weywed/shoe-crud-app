const pool = require('./db')

const getProducts = async () => {
    const result = await pool.query(`
        SELECT products.*,
               categories.name AS category,
               manufacturers.name AS manufacturer,
               suppliers.name AS supplier
        FROM products
        JOIN categories ON products.category_id = categories.id
        JOIN manufacturers ON products.manufacturer_id = manufacturers.id
        JOIN suppliers ON products.supplier_id = suppliers.id
        ORDER BY products.id
    `)

    return result.rows
}

const getProductById = async (id) => {
    const result = await pool.query(
        'SELECT * FROM products WHERE id = $1',
        [id]
    )

    return result.rows[0]
}

const getAttributes = async () => {
    const categories = await pool.query(
        'SELECT * FROM categories ORDER BY name'
    )

    const manufacturers = await pool.query(
        'SELECT * FROM manufacturers ORDER BY name'
    )

    const suppliers = await pool.query(
        'SELECT * FROM suppliers ORDER BY name'
    )

    return {
        categories: categories.rows,
        manufacturers: manufacturers.rows,
        suppliers: suppliers.rows
    }
}

const createProduct = async (data) => {
    const result = await pool.query(`
        INSERT INTO products
        (article, name, unit, price, supplier_id,
        manufacturer_id, category_id, discount,
        stock_quantity, description, photo)
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
        RETURNING *
    `, [
        data.article,
        data.name,
        data.unit,
        data.price,
        data.supplier_id,
        data.manufacturer_id,
        data.category_id,
        data.discount,
        data.stock_quantity,
        data.description,
        data.photo
    ])

    return result.rows[0]
}

const updateProduct = async (id, data) => {
    const result = await pool.query(`
        UPDATE products SET
            article = $1,
            name = $2,
            unit = $3,
            price = $4,
            supplier_id = $5,
            manufacturer_id = $6,
            category_id = $7,
            discount = $8,
            stock_quantity = $9,
            description = $10,
            photo = $11
        WHERE id = $12
        RETURNING *
    `, [
        data.article,
        data.name,
        data.unit,
        data.price,
        data.supplier_id,
        data.manufacturer_id,
        data.category_id,
        data.discount,
        data.stock_quantity,
        data.description,
        data.photo,
        id
    ])

    return result.rows[0]
}

const deleteProduct = async (id) => {
    const result = await pool.query(`
        DELETE FROM products
        WHERE id = $1
        AND NOT EXISTS (
            SELECT 1 FROM order_items
            WHERE product_id = $1
            OR product_id IN (
                SELECT extra_product_id
                FROM product_extras
                WHERE product_id = $1
            )
        )
        RETURNING *
    `, [id])

    return result.rows[0]
}

module.exports = {
    getProducts,
    getProductById,
    getAttributes,
    createProduct,
    updateProduct,
    deleteProduct
}