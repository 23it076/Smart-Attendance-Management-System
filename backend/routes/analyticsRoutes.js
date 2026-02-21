const express = require('express');
const router = express.Router();
const auth = require('../middleware/authMiddleware');
const Attendance = require('../models/Attendance');
const Class = require('../models/Class');
const Session = require('../models/Session');

// @route   GET api/analytics/student/history
// @desc    Get logged in student's attendance history
// @access  Private (Student)
router.get('/student/history', auth, async (req, res) => {
    try {
        const history = await Attendance.find({ student: req.user.id })
            .populate('class', ['name', 'subject'])
            .populate('session', ['startTime'])
            .sort({ timestamp: -1 });

        // Calculate stats
        const total = history.length;
        const present = history.filter(h => h.status === 'present').length;
        // This 'total' is just how many times they marked. 
        // Real % needs total sessions held. We can approximate for now or assume they only try to mark when present.
        // Better: Fetch all classes user is enrolled in, count total sessions for those classes.

        // Let's do a slightly better stat calculation
        const enrolledClasses = await Class.find({ students: req.user.id });
        const classIds = enrolledClasses.map(c => c._id);

        // Find total sessions for these classes
        const totalSessionsPossible = await Session.countDocuments({ class: { $in: classIds } });

        const percentage = totalSessionsPossible === 0 ? 0 : (present / totalSessionsPossible * 100);

        res.json({
            history,
            stats: {
                totalSessions: totalSessionsPossible,
                presentCount: present,
                percentage
            }
        });

    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

// @route   GET api/analytics/teacher/stats
// @desc    Get stats for all classes taught by teacher
// @access  Private (Teacher)
router.get('/teacher/stats', auth, async (req, res) => {
    if (req.user.role !== 'teacher') {
        return res.status(401).json({ msg: 'Not authorized' });
    }

    try {
        const classes = await Class.find({ teacher: req.user.id });
        const stats = [];

        for (const cls of classes) {
            const studentCount = cls.students.length;

            // Total sessions for this class
            const totalSessions = await Session.countDocuments({ class: cls._id });

            // Total attendance records
            const totalAttendance = await Attendance.countDocuments({ class: cls._id, status: 'present' });

            const expectedAttendance = totalSessions * studentCount;
            const avgAttendance = expectedAttendance === 0 ? 0 : (totalAttendance / expectedAttendance * 100);

            stats.push({
                classId: cls._id,
                className: cls.name,
                subject: cls.subject,
                studentCount,
                totalSessions,
                avgAttendance
            });
        }

        res.json(stats);

    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

module.exports = router;
