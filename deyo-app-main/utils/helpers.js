const User = require("../models/User");

// utils/helpers.js
function getRandomElements(array, count) {
    let shuffled = array.sort(() => 0.5 - Math.random());
    return shuffled.slice(0, count);
}

async function syncFirebaseUser(firebaseUser) {
    const existingUser = await User.findOne({ email: firebaseUser.email });
    if (!existingUser) {
      await User.create({
        name: firebaseUser.name || "Unknown",
        email: firebaseUser.email,
        password: "firebase", // Placeholder (never used)
        role: "player",
      });
    }
  }
  

export default { getRandomElements, syncFirebaseUser };


