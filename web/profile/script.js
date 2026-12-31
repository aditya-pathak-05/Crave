
// Show notification
function showMessage(message) {
    const toast = document.getElementById("toast");

    toast.textContent = message;
    toast.classList.add("show");

    setTimeout(() => {
        toast.classList.remove("show");
    }, 2500);
}

// Edit profile
function editProfile() {
    const name = prompt("Enter your name:");
    if (!name || !name.trim()) return;

    const email = prompt("Enter your email:");
    if (!email || !email.trim()) return;

    document.getElementById("userName").textContent = name.trim();
    document.getElementById("userEmail").textContent = email.trim();

    showMessage("Profile updated successfully!");
}

// Reorder food
function reorder(food) {
    showMessage("Added " + food + " to your cart!");
}

// Add address
function addAddress() {
    const address = prompt("Enter your new delivery address:");

    if (address && address.trim()) {
        showMessage("New address saved: " + address);
    }
}

// Edit address
function editAddress() {
    showMessage("Address management opened!");
}

// Premium membership
function showPremium() {
    showMessage("Welcome to CRAVE PLUS! Membership details coming soon.");
}

// Dark mode
const darkMode = document.getElementById("darkMode");

darkMode.addEventListener("change", function() {
    document.body.classList.toggle("dark", this.checked);

    showMessage(
        this.checked ? "Dark mode enabled 🌙" : "Light mode enabled ☀️"
    );
});
