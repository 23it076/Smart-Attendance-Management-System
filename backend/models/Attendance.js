const mongoose = require('mongoose');

const AttendanceSchema = new mongoose.Schema({
    session: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Session',
        required: true,
    },
    student: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
        required: true,
    },
    class: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Class',
        required: true,
    },
    status: {
        type: String,
        enum: ['present', 'absent', 'late'],
        default: 'present',
    },
    timestamp: {
        type: Date,
        default: Date.now,
    },
});

// Prevent duplicate attendance for the same session
AttendanceSchema.index({ session: 1, student: 1 }, { unique: true });

module.exports = mongoose.model('Attendance', AttendanceSchema);
