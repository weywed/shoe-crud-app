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

module.exports = {
    getProducts
}