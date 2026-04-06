const mongoose = require('mongoose');

const connectDB = async () => {
    try {
        console.log("MONGO_URI =", process.env.MONGO_URI);

        const conn = await mongoose.connect(process.env.MONGO_URI, {
            family: 4   // ✅ keep this to force IPv4
        });

        console.log(`MongoDB Connected: ${conn.connection.host}`);
    } catch (err) {
        console.error("Database Error:", err.message);
        process.exit(1);
    }
};

module.exports = connectDB;
