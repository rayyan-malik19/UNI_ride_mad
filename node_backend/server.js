const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// DATABASE with CATEGORIES
let rides = [
    { id: 1, name: "Rayyan", route: "I-8 to Riphah", time: "08:00 AM", price: "200", phone: "0300-123", category: "Economy" },
    { id: 2, name: "Siyab", route: "Saddar to Riphah", time: "08:30 AM", price: "300", phone: "0321-456", category: "Comfort" },
    { id: 3, name: "Ali", route: "Hostel to Campus", time: "08:15 AM", price: "100", phone: "0333-789", category: "Bike" },
    { id: 4, name: "Hamza", route: "G-10 to Blue Area", time: "09:00 AM", price: "150", phone: "0300-999", category: "Economy" }
];

app.get('/api/rides', (req, res) => {
    res.json(rides);
});

app.post('/api/rides', (req, res) => {
    const newRide = req.body;
    newRide.id = Date.now();
    // Default to Economy if not provided
    if (!newRide.category) newRide.category = "Economy";
    rides.push(newRide);
    res.status(201).json({ message: "Added" });
});

app.delete('/api/rides/:id', (req, res) => {
    const id = parseInt(req.params.id);
    rides = rides.filter(r => r.id !== id);
    res.json({ message: "Deleted" });
});

app.listen(3000, () => console.log("UNI Rides Server running on 3000"));