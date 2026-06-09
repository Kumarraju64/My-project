/**
 * Smart Expense Tracker - Dark Mode / Theme Manager
 */

// Immediately apply theme before document rendering to prevent flashing
(function() {
    const savedTheme = localStorage.getItem("tracker-theme") || "light";
    document.documentElement.setAttribute("data-theme", savedTheme);
})();

document.addEventListener("DOMContentLoaded", () => {
    const themeToggleBtn = document.getElementById("theme-toggle");
    
    // Set initial icon based on current theme
    updateThemeIcon();

    if (themeToggleBtn) {
        themeToggleBtn.addEventListener("click", () => {
            const currentTheme = document.documentElement.getAttribute("data-theme") || "light";
            const newTheme = currentTheme === "light" ? "dark" : "light";
            
            document.documentElement.setAttribute("data-theme", newTheme);
            localStorage.setItem("tracker-theme", newTheme);
            
            updateThemeIcon();
        });
    }
    
    // Sidebar toggle handler for small screens
    const sidebarToggleBtn = document.getElementById("sidebar-toggle");
    const sidebar = document.querySelector(".sidebar");
    
    if (sidebarToggleBtn && sidebar) {
        sidebarToggleBtn.addEventListener("click", (e) => {
            e.stopPropagation();
            sidebar.classList.toggle("show");
        });

        // Close sidebar if clicking outside on mobile
        document.addEventListener("click", (e) => {
            if (sidebar.classList.contains("show") && !sidebar.contains(e.target) && e.target !== sidebarToggleBtn) {
                sidebar.classList.remove("show");
            }
        });
    }
});

function updateThemeIcon() {
    const themeToggleBtn = document.getElementById("theme-toggle");
    if (!themeToggleBtn) return;
    
    const currentTheme = document.documentElement.getAttribute("data-theme") || "light";
    
    if (currentTheme === "dark") {
        themeToggleBtn.innerHTML = '<i class="bi bi-sun-fill text-warning"></i>';
        themeToggleBtn.title = "Switch to Light Mode";
    } else {
        themeToggleBtn.innerHTML = '<i class="bi bi-moon-stars-fill"></i>';
        themeToggleBtn.title = "Switch to Dark Mode";
    }
}
