const express = require('express');
const router = express.Router();
const auth = require('../middleware/authMiddleware');
const Class = require('../models/Class');
const User = require('../models/User');

// @route   POST api/classes
// @desc    Create a class
// @access  Private (Teacher only)
router.post('/', auth, async (req, res) => {
    if (req.user.role !== 'teacher') {
        return res.status(401).json({ msg: 'Not authorized as teacher' });
    }

    const { name, subject } = req.body;

    try {
        const newClass = new Class({
            name,
            subject,
            teacher: req.user.id,
        });

        const savedClass = await newClass.save();
        res.json(savedClass);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

// @route   GET api/classes
// @desc    Get all classes for logged in user
// @access  Private
router.get('/', auth, async (req, res) => {
    try {
        let classes;
        if (req.user.role === 'teacher') {
            classes = await Class.find({ teacher: req.user.id });
        } else {
            classes = await Class.find({ students: req.user.id });
        }
        res.json(classes);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

// @route   POST api/classes/:id/enroll
// @desc    Enroll a student in a class (Simple version: generic add via email)
// @access  Private (Teacher)
router.post('/:id/enroll', auth, async (req, res) => {
    if (req.user.role !== 'teacher') {
        return res.status(401).json({ msg: 'Not authorized' });
    }

    const { studentEmail } = req.body;

    try {
        const student = await User.findOne({ email: studentEmail });
        if (!student) {
            return res.status(404).json({ msg: 'Student not found' });
        }

        const classObj = await Class.findById(req.params.id);
        if (!classObj) {
            return res.status(404).json({ msg: 'Class not found' });
        }

        // Check ownership
        if (classObj.teacher.toString() !== req.user.id) {
            return res.status(401).json({ msg: 'Not authorized' });
        }

        // Check if already enrolled
        if (classObj.students.includes(student.id)) {
            return res.status(400).json({ msg: 'Student already enrolled' });
        }

        classObj.students.push(student.id);
        await classObj.save();

        res.json(classObj);

    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

module.exports = router;
