package com.syaqil.laundryflow.laundryflow_mobile

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.syaqil.laundryflow/sqlite"
    private lateinit var dbHelper: LaundryDbHelper

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        dbHelper = LaundryDbHelper(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "authenticate" -> {
                            val username = call.argument<String>("username").orEmpty().trim()
                            val password = call.argument<String>("password").orEmpty()
                            result.success(dbHelper.authenticate(username, password))
                        }
                        "getServices" -> result.success(dbHelper.getServices())
                        "updateServicePrice" -> {
                            val id = call.argument<Int>("id") ?: 0
                            val price = call.argument<Int>("price") ?: 0
                            result.success(dbHelper.updateServicePrice(id, price))
                        }
                        "getOrders" -> result.success(dbHelper.getOrders())
                        "createOrder" -> {
                            val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
                            result.success(dbHelper.createOrder(args))
                        }
                        "updateOrderStatus" -> {
                            val id = call.argument<Int>("id") ?: 0
                            val status = call.argument<String>("status").orEmpty()
                            result.success(dbHelper.updateOrderStatus(id, status))
                        }
                        "markOrderPaid" -> {
                            val id = call.argument<Int>("id") ?: 0
                            val method = call.argument<String>("payment_method") ?: "cash"
                            val paidAmount = call.argument<Int>("paid_amount") ?: 0
                            val changeAmount = call.argument<Int>("change_amount") ?: 0
                            result.success(dbHelper.markOrderPaid(id, method, paidAmount, changeAmount))
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("SQLITE_ERROR", e.message, null)
                }
            }
    }
}

private class LaundryDbHelper(context: Context) :
    SQLiteOpenHelper(context, "syaqil_laundry.db", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                username TEXT UNIQUE NOT NULL,
                password TEXT NOT NULL,
                full_name TEXT NOT NULL,
                role TEXT NOT NULL
            )
            """.trimIndent()
        )
        db.execSQL(
            """
            CREATE TABLE services (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                price INTEGER NOT NULL,
                unit TEXT NOT NULL,
                duration_hours INTEGER NOT NULL
            )
            """.trimIndent()
        )
        db.execSQL(
            """
            CREATE TABLE orders (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                code TEXT UNIQUE NOT NULL,
                customer_name TEXT NOT NULL,
                customer_phone TEXT NOT NULL,
                service_id INTEGER NOT NULL,
                service_name TEXT NOT NULL,
                service_unit TEXT NOT NULL,
                unit_price INTEGER NOT NULL,
                weight REAL NOT NULL,
                total_amount INTEGER NOT NULL,
                status TEXT NOT NULL,
                payment_status TEXT NOT NULL,
                payment_method TEXT NOT NULL,
                paid_amount INTEGER NOT NULL DEFAULT 0,
                change_amount INTEGER NOT NULL DEFAULT 0,
                created_at_ms INTEGER NOT NULL,
                estimated_done_ms INTEGER NOT NULL
            )
            """.trimIndent()
        )
        seedInitialData(db)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        db.execSQL("DROP TABLE IF EXISTS orders")
        db.execSQL("DROP TABLE IF EXISTS services")
        db.execSQL("DROP TABLE IF EXISTS users")
        onCreate(db)
    }

    private fun seedInitialData(db: SQLiteDatabase) {
        val users = listOf(
            arrayOf("owner.desi", "123456", "Desi Gusrianita", "owner"),
            arrayOf("kasir.outlet1", "123456", "Karyawan", "cashier"),
        )
        for (u in users) {
            val cv = ContentValues().apply {
                put("username", u[0])
                put("password", u[1])
                put("full_name", u[2])
                put("role", u[3])
            }
            db.insert("users", null, cv)
        }

        val services = listOf(
            Triple("Cuci Komplit", 7000, "kg" to 24),
            Triple("Cuci Kering", 5000, "kg" to 24),
            Triple("Setrika Saja", 4000, "kg" to 24),
            Triple("Express 1 Hari", 10000, "kg" to 24),
            Triple("Bedcover Besar", 35000, "pcs" to 48),
        )
        for (s in services) {
            val cv = ContentValues().apply {
                put("name", s.first)
                put("price", s.second)
                put("unit", s.third.first)
                put("duration_hours", s.third.second)
            }
            db.insert("services", null, cv)
        }

        val now = System.currentTimeMillis()
        val hour = 3_600_000L
        val day = 24 * hour

        seedOrder(
            db, "SQL-098", "Kak Nadia", "081270001122",
            1, "Cuci Komplit", "kg", 7000, 5.0, 35000,
            "selesai", "paid", "cash", 35000, 0,
            now - 3 * day, now - 2 * day
        )
        seedOrder(
            db, "SQL-099", "Pak Agus", "085355443322",
            2, "Cuci Kering", "kg", 5000, 3.0, 15000,
            "selesai", "paid", "qris", 15000, 0,
            now - 4 * hour, now + 20 * hour
        )
        seedOrder(
            db, "SQL-100", "Ibu Dewi", "081266778899",
            1, "Cuci Komplit", "kg", 7000, 6.0, 42000,
            "selesai", "paid", "cash", 50000, 8000,
            now - 3 * hour, now + 21 * hour
        )
        seedOrder(
            db, "SQL-101", "Mas Bima", "082284110055",
            3, "Setrika Saja", "kg", 4000, 5.0, 20000,
            "antri", "unpaid", "later", 0, 0,
            now - 2 * hour, now + 22 * hour
        )
        seedOrder(
            db, "SQL-102", "Mbak Sari", "085274889900",
            5, "Bedcover Besar", "pcs", 35000, 1.0, 35000,
            "disetrika", "paid", "cash", 35000, 0,
            now - 2 * hour, now + 46 * hour
        )
        seedOrder(
            db, "SQL-103", "Pak Hendra", "081363451122",
            4, "Express 1 Hari", "kg", 10000, 3.0, 30000,
            "siapAmbil", "paid", "qris", 30000, 0,
            now - 1 * hour, now + 23 * hour
        )
        seedOrder(
            db, "SQL-104", "Ibu Rina", "081234567890",
            1, "Cuci Komplit", "kg", 7000, 4.0, 28000,
            "dicuci", "unpaid", "later", 0, 0,
            now - 30 * 60_000L, now + 24 * hour
        )
    }

    private fun seedOrder(
        db: SQLiteDatabase,
        code: String,
        customerName: String,
        customerPhone: String,
        serviceId: Int,
        serviceName: String,
        serviceUnit: String,
        unitPrice: Int,
        weight: Double,
        totalAmount: Int,
        status: String,
        paymentStatus: String,
        paymentMethod: String,
        paidAmount: Int,
        changeAmount: Int,
        createdAtMs: Long,
        estimatedDoneMs: Long,
    ) {
        val cv = ContentValues().apply {
            put("code", code)
            put("customer_name", customerName)
            put("customer_phone", customerPhone)
            put("service_id", serviceId)
            put("service_name", serviceName)
            put("service_unit", serviceUnit)
            put("unit_price", unitPrice)
            put("weight", weight)
            put("total_amount", totalAmount)
            put("status", status)
            put("payment_status", paymentStatus)
            put("payment_method", paymentMethod)
            put("paid_amount", paidAmount)
            put("change_amount", changeAmount)
            put("created_at_ms", createdAtMs)
            put("estimated_done_ms", estimatedDoneMs)
        }
        db.insert("orders", null, cv)
    }

    fun authenticate(username: String, password: String): Map<String, Any?>? {
        readableDatabase.rawQuery(
            "SELECT id, username, full_name, role FROM users WHERE LOWER(username) = LOWER(?) AND password = ? LIMIT 1",
            arrayOf(username, password)
        ).use { c ->
            if (!c.moveToFirst()) return null
            return mapOf(
                "id" to c.getInt(0),
                "username" to c.getString(1),
                "full_name" to c.getString(2),
                "role" to c.getString(3),
            )
        }
    }

    fun getServices(): List<Map<String, Any?>> {
        val list = mutableListOf<Map<String, Any?>>()
        readableDatabase.rawQuery(
            "SELECT id, name, price, unit, duration_hours FROM services ORDER BY id ASC",
            null
        ).use { c ->
            while (c.moveToNext()) {
                list.add(
                    mapOf(
                        "id" to c.getInt(0),
                        "name" to c.getString(1),
                        "price" to c.getInt(2),
                        "unit" to c.getString(3),
                        "duration_hours" to c.getInt(4),
                    )
                )
            }
        }
        return list
    }

    fun updateServicePrice(id: Int, price: Int): List<Map<String, Any?>> {
        val cv = ContentValues().apply { put("price", price) }
        writableDatabase.update("services", cv, "id = ?", arrayOf(id.toString()))
        return getServices()
    }

    fun getOrders(): List<Map<String, Any?>> {
        val list = mutableListOf<Map<String, Any?>>()
        readableDatabase.rawQuery(
            "SELECT * FROM orders ORDER BY id DESC",
            null
        ).use { c ->
            while (c.moveToNext()) {
                list.add(cursorToOrder(c))
            }
        }
        return list
    }

    fun createOrder(args: Map<*, *>): Map<String, Any?> {
        val db = writableDatabase
        db.beginTransaction()
        try {
            var nextNum = 105
            db.rawQuery("SELECT code FROM orders ORDER BY id DESC LIMIT 1", null).use { c ->
                if (c.moveToFirst()) {
                    val lastCode = c.getString(0)
                    val parsed = lastCode.removePrefix("SQL-").toIntOrNull()
                    if (parsed != null && parsed >= nextNum) {
                        nextNum = parsed + 1
                    }
                }
            }
            val code = "SQL-$nextNum"
            val cv = ContentValues().apply {
                put("code", code)
                put("customer_name", args["customer_name"]?.toString().orEmpty())
                put("customer_phone", args["customer_phone"]?.toString().orEmpty())
                put("service_id", (args["service_id"] as? Number)?.toInt() ?: 1)
                put("service_name", args["service_name"]?.toString().orEmpty())
                put("service_unit", args["service_unit"]?.toString() ?: "kg")
                put("unit_price", (args["unit_price"] as? Number)?.toInt() ?: 0)
                put("weight", (args["weight"] as? Number)?.toDouble() ?: 1.0)
                put("total_amount", (args["total_amount"] as? Number)?.toInt() ?: 0)
                put("status", args["status"]?.toString() ?: "antri")
                put("payment_status", args["payment_status"]?.toString() ?: "unpaid")
                put("payment_method", args["payment_method"]?.toString() ?: "later")
                put("paid_amount", (args["paid_amount"] as? Number)?.toInt() ?: 0)
                put("change_amount", (args["change_amount"] as? Number)?.toInt() ?: 0)
                put("created_at_ms", (args["created_at_ms"] as? Number)?.toLong() ?: System.currentTimeMillis())
                put("estimated_done_ms", (args["estimated_done_ms"] as? Number)?.toLong() ?: System.currentTimeMillis())
            }
            val rowId = db.insertOrThrow("orders", null, cv)
            db.setTransactionSuccessful()
            return getOrderById(db, rowId.toInt())
        } finally {
            db.endTransaction()
        }
    }

    fun updateOrderStatus(id: Int, status: String): Map<String, Any?> {
        val db = writableDatabase
        val cv = ContentValues().apply { put("status", status) }
        db.update("orders", cv, "id = ?", arrayOf(id.toString()))
        return getOrderById(db, id)
    }

    fun markOrderPaid(id: Int, method: String, paidAmount: Int, changeAmount: Int): Map<String, Any?> {
        val db = writableDatabase
        val cv = ContentValues().apply {
            put("payment_status", "paid")
            put("payment_method", method)
            put("paid_amount", paidAmount)
            put("change_amount", changeAmount)
        }
        db.update("orders", cv, "id = ?", arrayOf(id.toString()))
        return getOrderById(db, id)
    }

    private fun getOrderById(db: SQLiteDatabase, id: Int): Map<String, Any?> {
        db.rawQuery("SELECT * FROM orders WHERE id = ? LIMIT 1", arrayOf(id.toString())).use { c ->
            if (c.moveToFirst()) return cursorToOrder(c)
        }
        throw IllegalStateException("Order #$id tidak ditemukan.")
    }

    private fun cursorToOrder(c: Cursor): Map<String, Any?> = mapOf(
        "id" to c.getInt(c.getColumnIndexOrThrow("id")),
        "code" to c.getString(c.getColumnIndexOrThrow("code")),
        "customer_name" to c.getString(c.getColumnIndexOrThrow("customer_name")),
        "customer_phone" to c.getString(c.getColumnIndexOrThrow("customer_phone")),
        "service_id" to c.getInt(c.getColumnIndexOrThrow("service_id")),
        "service_name" to c.getString(c.getColumnIndexOrThrow("service_name")),
        "service_unit" to c.getString(c.getColumnIndexOrThrow("service_unit")),
        "unit_price" to c.getInt(c.getColumnIndexOrThrow("unit_price")),
        "weight" to c.getDouble(c.getColumnIndexOrThrow("weight")),
        "total_amount" to c.getInt(c.getColumnIndexOrThrow("total_amount")),
        "status" to c.getString(c.getColumnIndexOrThrow("status")),
        "payment_status" to c.getString(c.getColumnIndexOrThrow("payment_status")),
        "payment_method" to c.getString(c.getColumnIndexOrThrow("payment_method")),
        "paid_amount" to c.getInt(c.getColumnIndexOrThrow("paid_amount")),
        "change_amount" to c.getInt(c.getColumnIndexOrThrow("change_amount")),
        "created_at_ms" to c.getLong(c.getColumnIndexOrThrow("created_at_ms")),
        "estimated_done_ms" to c.getLong(c.getColumnIndexOrThrow("estimated_done_ms")),
    )
}
