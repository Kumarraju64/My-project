<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User, dao.ExpenseDAO, dao.IncomeDAO, java.util.Map, java.util.HashMap" %>
<%
    // Session Verification
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    ExpenseDAO expenseDAO = new ExpenseDAO();
    IncomeDAO incomeDAO = new IncomeDAO();

    double totalIncome = incomeDAO.getTotalIncomeByUser(currentUser.getUserId());
    double totalExpense = expenseDAO.getTotalExpenseByUser(currentUser.getUserId());
    double totalSavings = totalIncome - totalExpense;

    // Get aggregated analytics maps
    Map<String, Double> categoryReport = expenseDAO.getCategoryWiseReport(currentUser.getUserId());
    Map<String, Double> monthlyReport = expenseDAO.getMonthlyReport(currentUser.getUserId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports & Analytics - Smart Expense Tracker</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Custom Style -->
    <link href="css/style.css" rel="stylesheet">
    
    <!-- Chart.js CDN -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <!-- SheetJS (XLSX) CDN -->
    <script src="https://cdn.jsdelivr.net/npm/xlsx@0.18.5/dist/xlsx.full.min.js"></script>
    <!-- jsPDF UMD CDN -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    <!-- Theme Manager script -->
    <script src="js/theme.js"></script>
</head>
<body>

    <div class="app-container">
        <!-- Sidebar Navigation -->
        <aside class="sidebar">
            <div class="sidebar-brand">
                <i class="bi bi-wallet2 text-primary"></i>
                <span>Tracker Panel</span>
            </div>
            <ul class="sidebar-menu">
                <li class="sidebar-item">
                    <a href="dashboard.jsp" class="sidebar-link">
                        <i class="bi bi-speedometer2"></i>Dashboard
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="addIncome.jsp" class="sidebar-link">
                        <i class="bi bi-cash-stack"></i>Manage Income
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="viewExpense.jsp" class="sidebar-link">
                        <i class="bi bi-list-ul"></i>View Expenses
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="addExpense.jsp" class="sidebar-link">
                        <i class="bi bi-plus-circle"></i>Add Expense
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="categories.jsp" class="sidebar-link">
                        <i class="bi bi-tags"></i>Categories
                    </a>
                </li>
                <li class="sidebar-item active">
                    <a href="reports.jsp" class="sidebar-link">
                        <i class="bi bi-bar-chart-line"></i>Reports & Charts
                    </a>
                </li>
                <li class="sidebar-item">
                    <a href="profile.jsp" class="sidebar-link">
                        <i class="bi bi-person-gear"></i>My Profile
                    </a>
                </li>
            </ul>
            <div class="sidebar-footer">
                <a href="logout" class="sidebar-link text-danger">
                    <i class="bi bi-box-arrow-right"></i>Logout
                </a>
            </div>
        </aside>

        <!-- Main Content Panel -->
        <main class="main-content">
            <!-- Content Header -->
            <header class="content-header d-print-none">
                <div class="header-title">
                    <h2>Financial Reports & Analytics</h2>
                    <p>Audit cashflow allocations, monthly savings ratios, and download reports.</p>
                </div>
                <div class="header-actions">
                    <button id="sidebar-toggle" class="btn btn-outline-primary d-lg-none" type="button">
                        <i class="bi bi-list"></i>
                    </button>
                    <button id="theme-toggle" class="theme-toggle-btn" type="button">
                        <i class="bi bi-moon-stars-fill"></i>
                    </button>
                </div>
            </header>

            <!-- Export Buttons (Hidden in print) -->
            <div class="d-flex justify-content-between align-items-center mb-4 d-print-none flex-wrap gap-2">
                <h5 class="mb-0 font-semibold text-secondary">Summary Overview</h5>
                <div class="d-flex gap-2">
                    <button onclick="exportToExcel()" class="btn btn-outline-success btn-sm">
                        <i class="bi bi-file-earmark-excel me-1"></i>Download Excel Sheet
                    </button>
                    <button onclick="exportToPDF()" class="btn btn-primary btn-sm">
                        <i class="bi bi-file-earmark-pdf me-1"></i>Export Report to PDF
                    </button>
                </div>
            </div>

            <!-- printable report section wrapper -->
            <div id="printable-area">
                <!-- Print Header (Visible only when printing) -->
                <div class="d-none d-print-block mb-4 text-center">
                    <h3>Smart Expense Tracker - Financial Report</h3>
                    <p class="text-secondary small">Generated for User: <%= currentUser.getFullName() %> (<%= currentUser.getEmail() %>) on <span id="print-date"></span></p>
                    <hr>
                </div>

                <!-- Stats summary columns -->
                <div class="row g-4 mb-4">
                    <div class="col-md-4">
                        <div class="card-stats border border-success-subtle">
                            <div class="card-stats-title">Total Incomes</div>
                            <div class="card-stats-value text-success">₹<%= String.format("%.2f", totalIncome) %></div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card-stats border border-danger-subtle">
                            <div class="card-stats-title">Total Expenses</div>
                            <div class="card-stats-value text-danger">₹<%= String.format("%.2f", totalExpense) %></div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card-stats border border-primary-subtle">
                            <div class="card-stats-title">Savings Balance</div>
                            <div class="card-stats-value text-primary">₹<%= String.format("%.2f", totalSavings) %></div>
                        </div>
                    </div>
                </div>

                <!-- Analytical Charts -->
                <div class="row g-4 mb-4">
                    <!-- Pie Chart: Category distribution -->
                    <div class="col-lg-6">
                        <div class="custom-table-card h-100">
                            <h6 class="mb-3 font-semibold text-center"><i class="bi bi-pie-chart text-primary me-2"></i>Expense Distribution (Category-wise)</h6>
                            <% if (categoryReport.isEmpty()) { %>
                                <div class="text-center py-5 text-muted">No category data recorded yet.</div>
                            <% } else { %>
                                <div style="position: relative; height:320px; width:100%">
                                    <canvas id="categoryChart"></canvas>
                                </div>
                            <% } %>
                        </div>
                    </div>
                    
                    <!-- Bar Chart: Monthly trends -->
                    <div class="col-lg-6">
                        <div class="custom-table-card h-100">
                            <h6 class="mb-3 font-semibold text-center"><i class="bi bi-graph-up text-primary me-2"></i>Monthly Spending Trends</h6>
                            <% if (monthlyReport.isEmpty()) { %>
                                <div class="text-center py-5 text-muted">No monthly trend data recorded yet.</div>
                            <% } else { %>
                                <div style="position: relative; height:320px; width:100%">
                                    <canvas id="monthlyChart"></canvas>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- Data Tables -->
                <div class="row g-4">
                    <div class="col-lg-12">
                        <div class="custom-table-card">
                            <h6 class="mb-4 font-semibold"><i class="bi bi-grid-3x3-gap text-primary me-2"></i>Category Spending Summary</h6>
                            <% if (categoryReport.isEmpty()) { %>
                                <div class="text-center py-4 text-muted">No categorised logs.</div>
                            <% } else { %>
                                <div class="table-responsive">
                                    <table id="report-table" class="table align-middle">
                                        <thead>
                                            <tr>
                                                <th>Category Name</th>
                                                <th>Access Level</th>
                                                <th class="text-end">Total Allocation Spent</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% 
                                                for (Map.Entry<String, Double> entry : categoryReport.entrySet()) {
                                            %>
                                                <tr>
                                                    <td><strong><%= entry.getKey() %></strong></td>
                                                    <td>
                                                        <span class="badge bg-primary-light text-primary">Active Channel</span>
                                                    </td>
                                                    <td class="text-end font-semibold amount-expense">
                                                        -₹<%= String.format("%.2f", entry.getValue()) %>
                                                    </td>
                                                </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div> <!-- printable wrapper ends -->
        </main>
    </div>

    <!-- Scripting for Chart configurations & data mappings -->
    <script>
        // Set dynamic date in printable sheet
        document.getElementById("print-date").textContent = new Date().toLocaleDateString();

        // 1. Data arrays parsed directly from Java controller variables
        const categoryLabels = [];
        const categoryData = [];
        <% for (Map.Entry<String, Double> entry : categoryReport.entrySet()) { %>
            categoryLabels.push("<%= entry.getKey() %>");
            categoryData.push(<%= entry.getValue() %>);
        <% } %>

        const monthlyLabels = [];
        const monthlyData = [];
        <% for (Map.Entry<String, Double> entry : monthlyReport.entrySet()) { %>
            monthlyLabels.push("<%= entry.getKey() %>");
            monthlyData.push(<%= entry.getValue() %>);
        <% } %>

        // 2. Render Category Pie Chart
        if (categoryLabels.length > 0) {
            const ctxCat = document.getElementById('categoryChart').getContext('2d');
            new Chart(ctxCat, {
                type: 'pie',
                data: {
                    labels: categoryLabels,
                    datasets: [{
                        data: categoryData,
                        backgroundColor: [
                            '#4f46e5', '#10b981', '#ef4444', '#f59e0b', 
                            '#06b6d4', '#ec4899', '#8b5cf6', '#6b7280'
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                color: getComputedStyle(document.documentElement).getPropertyValue('--text-primary') || '#212529'
                            }
                        }
                    }
                }
            });
        }

        // 3. Render Monthly Spending Bar Chart
        if (monthlyLabels.length > 0) {
            const ctxMonth = document.getElementById('monthlyChart').getContext('2d');
            new Chart(ctxMonth, {
                type: 'bar',
                data: {
                    labels: monthlyLabels,
                    datasets: [{
                        label: 'Monthly Spending (₹)',
                        data: monthlyData,
                        backgroundColor: 'rgba(79, 70, 229, 0.75)',
                        borderColor: '#4f46e5',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                color: getComputedStyle(document.documentElement).getPropertyValue('--text-secondary') || '#6c757d'
                            }
                        },
                        x: {
                            ticks: {
                                color: getComputedStyle(document.documentElement).getPropertyValue('--text-secondary') || '#6c757d'
                            }
                        }
                    },
                    plugins: {
                        legend: {
                            display: false
                        }
                    }
                }
            });
        }

        // ==========================================
        // Export Operations (Excel & PDF)
        // ==========================================

        // Downloads category wise report in Excel spreadsheet format
        function exportToExcel() {
            const table = document.getElementById("report-table");
            if (!table) {
                alert("No table data available to download.");
                return;
            }
            
            // Build simple worksheet
            const wb = XLSX.utils.book_new();
            
            // Stats summary worksheet
            const summaryData = [
                ["Financial Report Summary", ""],
                ["Username", "<%= currentUser.getFullName() %>"],
                ["Email", "<%= currentUser.getEmail() %>"],
                ["Total Income", <%= totalIncome %>],
                ["Total Expense", <%= totalExpense %>],
                ["Total Savings", <%= totalSavings %>],
                ["", ""],
                ["Category Allocations", ""]
            ];
            
            // Add table rows to Excel
            <% for (Map.Entry<String, Double> entry : categoryReport.entrySet()) { %>
                summaryData.push(["<%= entry.getKey() %>", <%= entry.getValue() %>]);
            <% } %>

            const ws = XLSX.utils.aoa_to_sheet(summaryData);
            XLSX.utils.book_append_sheet(wb, ws, "Financial Report");
            
            // Download file
            XLSX.writeFile(wb, "Expense_Tracker_Report.xlsx");
        }

        // Triggers PDF rendering or printing layout
        function exportToPDF() {
            window.print(); // Native browser engine translates current dashboard into crisp PDF vector file cleanly!
        }
    </script>

    <!-- Bootstrap JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
