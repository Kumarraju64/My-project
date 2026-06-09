# Smart Expense Tracker - Project Guide & Documentation

This document contains full setup procedures, system architecture descriptions, UML & ER diagrams, and interview Viva Q&As for the **Smart Expense Tracker** project.

---

## 1. Project Overview & MVC Architecture
The **Smart Expense Tracker** is a full-stack Java web application designed following the **Model-View-Controller (MVC)** architectural pattern:
- **Model Layer (`model/`)**: Java classes mapping directly to database records (`User.java`, `Expense.java`, `Income.java`, `Category.java`).
- **View Layer (`WebContent/`)**: User interface built with **HTML5, CSS3, JavaScript, JSPs**, and styled dynamically using **Bootstrap 5**.
- **Controller Layer (`controller/`)**: Servlets managing requests, performing inputs validation, executing DAO workflows, and dispatching views.
- **DAO Layer (`dao/`)**: Data Access Objects managing SQL calls with **PreparedStatement** to avoid SQL Injection vulnerability.
- **Utility Layer (`util/`)**: Contains connection drivers (`DBConnection.java`) and cryptography helpers (`PasswordHasher.java`).

---

## 2. Database Design (Entity-Relationship)

### Entity-Relationship Diagram
```mermaid
erDiagram
    USERS {
        int USER_ID PK
        string FULL_NAME
        string EMAIL UK
        string USERNAME UK
        string PASSWORD
        string MOBILE
        double BUDGET
        timestamp CREATED_AT
    }
    CATEGORY {
        int CATEGORY_ID PK
        string CATEGORY_NAME
        int USER_ID FK "Nullable (null = System Global)"
    }
    INCOME {
        int INCOME_ID PK
        int USER_ID FK
        string TITLE
        double AMOUNT
        date INCOME_DATE
        string DESCRIPTION
    }
    EXPENSE {
        int EXPENSE_ID PK
        int USER_ID FK
        int CATEGORY_ID FK
        string TITLE
        double AMOUNT
        date EXPENSE_DATE
        string DESCRIPTION
    }
    ADMIN {
        int ADMIN_ID PK
        string USERNAME UK
        string PASSWORD
    }

    USERS ||--o{ CATEGORY : "defines custom"
    USERS ||--o{ INCOME : "records"
    USERS ||--o{ EXPENSE : "records"
    CATEGORY ||--o{ EXPENSE : "classifies"
```

---

## 3. UML Class Diagram

```mermaid
classDiagram
    class DBConnection {
        -String DB_URL
        -String DB_USER
        -String DB_PASSWORD
        -String DB_DRIVER
        +getConnection() Connection
    }
    
    class PasswordHasher {
        +hashPassword(String password, String salt) String
    }

    class User {
        -int userId
        -String fullName
        -String email
        -String username
        -String password
        -String mobile
        -double budget
        -Timestamp createdAt
        +getters()
        +setters()
    }

    class UserDAO {
        +registerUser(User user) boolean
        +validateUser(String username, String password) User
        +getUserById(int id) User
        +updateProfile(User user) boolean
        +updateBudget(int id, double budget) boolean
        +changePassword(int id, String user, String old, String new) boolean
        +getAllUsers() List~User~
        +deleteUser(int id) boolean
    }

    class ExpenseDAO {
        +addExpense(Expense e) boolean
        +updateExpense(Expense e) boolean
        +deleteExpense(int id, int userId) boolean
        +getExpenseById(int id, int userId) Expense
        +getExpensesFiltered() List~Expense~
        +getCategoryWiseReport(int userId) Map~String, Double~
        +getMonthlyReport(int userId) Map~String, Double~
    }

    class RegisterServlet {
        #doPost(req, resp)
    }

    class LoginServlet {
        #doPost(req, resp)
    }

    class ExpenseServlet {
        #doPost(req, resp)
        #doGet(req, resp)
    }

    RegisterServlet --> UserDAO : calls
    LoginServlet --> UserDAO : calls
    ExpenseServlet --> ExpenseDAO : calls
    UserDAO ..> User : references
    ExpenseDAO ..> DBConnection : uses
    UserDAO ..> DBConnection : uses
    UserDAO ..> PasswordHasher : uses
```

---

# 4. Step-by-Step Execution Guide & Tomcat 10 Deployment

# Step 1: Set Up Oracle Database
1. Connect to your Oracle SQL Database (using SQL Developer, SQL*Plus, or Command Line).
2. Execute the queries inside the `database/schema.sql` file. This creates the required tables (`USERS`, `CATEGORY`, `INCOME`, `EXPENSE`, `ADMIN`) and seeds them with global category options, a demo admin account (`admin`/`admin123`), and a demo user account (`user`/`user123`).

# Step 2: Open and Import into Eclipse IDE
1. Open **Eclipse IDE for Enterprise Java and Web Developers**.
2. Click **File** > **Import** > **General** > **Existing Projects into Workspace**.
3. Select the root folder `SmartExpenseTracker` (which contains `src` and `WebContent`) and click **Finish**.

# Step 3: Add Oracle JDBC Driver (ojdbc)
1. Secure the Oracle JDBC driver JAR (typically `ojdbc11.jar` or `ojdbc8.jar`).
2. Copy the `.jar` file and paste it directly into the `WebContent/WEB-INF/lib/` folder.
3. Refresh the project in Eclipse (`F5`). Right-click the project, choose **Build Path** > **Configure Build Path**, and make sure it is added under Libraries.

# Step 4: Configure Database Connection
1. Open [DBConnection.java](file:///c:/Users/rraju/OneDrive%20-%20galgotiasuniversity.edu.in/Desktop/smart%20expance tracker/src/util/DBConnection.java).
2. Ensure the connection URL (`jdbc:oracle:thin:@localhost:1521:xe` or custom SID) and credentials match your database credentials.

# Step 5: Configure Tomcat 10 Server
1. Click the **Servers** tab at the bottom of Eclipse. If you don't see one, configure a new Tomcat 10 Server:
   - Click **No servers are available. Click this link to create a new server...**
   - Choose **Apache Tomcat v10.0** or **v10.1**.
   - Browse to your local Tomcat installation directory.
2. Right-click the Tomcat Server in the list, click **Add and Remove...**, select **SmartExpenseTracker**, and click **Add** to move it to the configured side.
3. Click **Finish**.

### Step 6: Start and Run
1. Right-click the project root > **Run As** > **Run on Server**.
2. Tomcat will compile, bind resources, and launch the application on: `http://localhost:8080/SmartExpenseTracker/login.jsp`.

---

## 5. UI Mockup Descriptions & Visual Layouts
The user interfaces are fully optimized with modern Bootstrap 5 styling:
- **Login Panel**: Simple screen with a glassmorphism card centered. A toggle switch allows switching between a standard "User" account login or "Admin" console login.
- **Dashboard View**: Responsive split-layout. The left side is a dark-theme sidebar containing links. The main side contains cards representing income, expenses, and savings. Standard users immediately see budget warning banners if their monthly spending hits **85%** or **100%** of their monthly budget limit.
- **Reports Dashboard**: Contains a side-by-side grid showing a Pie chart (spending categories) and Bar chart (monthly trends) loaded from `Chart.js`. A category list details individual spending metrics. Clicking "Download Excel Sheet" starts a direct download of a formatted spreadsheet using client-side SheetJS. Clicking "Export Report to PDF" triggers a print layout.

---

## 6. Viva Interview Questions & Answers

# Q1: Why did you use Tomcat 10, and did it require any package modifications?
**A:** Tomcat 10 implements Jakarta EE 9 and higher. This means all servlet classes must use the new `jakarta.servlet.*` package namespace instead of the older Java EE `javax.servlet.*` package namespace. 

# Q2: How did you prevent SQL Injection attacks in your JDBC code?
**A:** We used `PreparedStatement` instead of regular `Statement` for all database calls. A `PreparedStatement` compiles the SQL query beforehand. Any user input passed via parameters (`?`) is treated strictly as literal data values rather than executable SQL commands, neutralizing injection vectors.

# Q3: How is password security implemented in your project?
**A:** Passwords are not saved in plaintext. We implement a custom utility, `PasswordHasher.java`, that hashes the password using the `SHA-256` hashing algorithm concatenated with a unique user `salt` (which is their username). This prevents rainbow table lookups and makes it extremely difficult to reverse.

# Q4: How do custom categories work alongside system default categories?
**A:** The `CATEGORY` table has a nullable `USER_ID` column. System default categories have `USER_ID = NULL`, making them global and visible to everyone. When a user creates a custom category, the system links it to their specific `USER_ID`. Custom categories can be modified or deleted by the user, while system categories remain locked.

# Q5: How did you implement PDF and Excel exports without external JAR libraries?
**A:** Standard Java PDF/Excel libraries (like Apache POI or iText) are heavy and complex to configure in native dynamic web projects. To keep the project lightweight and reliable, we used standard, highly efficient JavaScript engines loaded from CDN:
- **SheetJS (XLSX)** transforms HTML/JS arrays into binary files download-ready in the browser.
- Native **`window.print()`** handles vector-crisp PDF layout formatting seamlessly.
