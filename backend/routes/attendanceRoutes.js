const express = require('express');
const router = express.Router();
const { v4: uuidv4 } = require('uuid');
const auth = require('../middleware/authMiddleware');
const Session = require('../models/Session');
const Attendance = require('../models/Attendance');
const Class = require('../models/Class');

// @route   POST api/attendance/session
// @desc    Start a new attendance session
// @access  Private (Teacher)
router.post('/session', auth, async (req, res) => {
    if (req.user.role !== 'teacher') {
        return res.status(401).json({ msg: 'Not authorized' });
    }

    const { classId } = req.body;

    try {
        // Check if class exists and belongs to teacher
        const classObj = await Class.findById(classId);
        if (!classObj || classObj.teacher.toString() !== req.user.id) {
            return res.status(404).json({ msg: 'Class not found or unauthorized' });
        }

        // End previous sessions for this class (optional logic)
        await Session.updateMany({ class: classId, isActive: true }, { isActive: false, endTime: Date.now() });

        const qrToken = uuidv4();

        const newSession = new Session({
            class: classId,
            teacher: req.user.id,
            qrToken,
            isActive: true,
        });

        const session = await newSession.save();
        res.json(session);

    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

// @route   POST api/attendance/mark
// @desc    Mark attendance via QR token
// @access  Private (Student)
router.post('/mark', auth, async (req, res) => {
    if (req.user.role !== 'student') {
        return res.status(401).json({ msg: 'Only students can mark attendance' });
    }

    const { qrToken } = req.body;

    try {
        // Find active session
        const session = await Session.findOne({ qrToken, isActive: true });
        if (!session) {
            return res.status(404).json({ msg: 'Invalid or expired QR code' });
        }

        // Check if student is enrolled in this class
        const classObj = await Class.findById(session.class);
        if (!classObj.students.includes(req.user.id)) {
            return res.status(403).json({ msg: 'You are not enrolled in this class' });
        }

        // Check for duplicate attendance
        const existingRecord = await Attendance.findOne({
            session: session.id,
            student: req.user.id
        });

        if (existingRecord) {
            return res.status(400).json({ msg: 'Attendance already marked' });
        }

        const newAttendance = new Attendance({
            session: session.id,
            student: req.user.id,
            class: session.class,
            status: 'present'
        });

        await newAttendance.save();

        // Return details for success screen
        res.json({
            msg: 'Attendance marked',
            class: classObj.name,
            subject: classObj.subject,
            date: newAttendance.timestamp
        });

    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

module.exports = router;
