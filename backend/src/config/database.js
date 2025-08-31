const oracledb = require('oracledb');
require('dotenv').config();

const dbConfig = {
    user: process.env.DB_USER || 'banking_user',
    password: process.env.DB_PASSWORD || 'banking_password',
    connectString: process.env.DB_CONNECT_STRING || 'localhost:1521/XE',
    poolMin: 2,
    poolMax: 10,
    poolIncrement: 1,
    poolTimeout: 60,
    stmtCacheSize: 30
};

let pool;

async function initializeDatabase() {
    try {
        pool = await oracledb.createPool(dbConfig);
        console.log('Oracle Database connection pool created successfully');
        return pool;
    } catch (error) {
        console.error('Error creating Oracle Database connection pool:', error);
        throw error;
    }
}

async function getConnection() {
    try {
        if (!pool) {
            await initializeDatabase();
        }
        return await pool.getConnection();
    } catch (error) {
        console.error('Error getting database connection:', error);
        throw error;
    }
}

async function closePool() {
    try {
        if (pool) {
            await pool.close(10);
            console.log('Oracle Database connection pool closed');
        }
    } catch (error) {
        console.error('Error closing database pool:', error);
    }
}

async function executeQuery(sql, binds = [], options = {}) {
    let connection;
    try {
        connection = await getConnection();
        const result = await connection.execute(sql, binds, {
            outFormat: oracledb.OUT_FORMAT_OBJECT,
            autoCommit: true,
            ...options
        });
        return result;
    } catch (error) {
        console.error('Database query error:', error);
        throw error;
    } finally {
        if (connection) {
            try {
                await connection.close();
            } catch (error) {
                console.error('Error closing connection:', error);
            }
        }
    }
}

async function executeProcedure(procedureName, binds = {}) {
    let connection;
    try {
        connection = await getConnection();
        const result = await connection.execute(
            `BEGIN ${procedureName}; END;`,
            binds,
            { autoCommit: true }
        );
        return result;
    } catch (error) {
        console.error('Procedure execution error:', error);
        throw error;
    } finally {
        if (connection) {
            try {
                await connection.close();
            } catch (error) {
                console.error('Error closing connection:', error);
            }
        }
    }
}

module.exports = {
    initializeDatabase,
    getConnection,
    closePool,
    executeQuery,
    executeProcedure,
    oracledb
};
