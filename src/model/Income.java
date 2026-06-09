package model;

import java.sql.Date;

/**
 * Model class representing an Income entry.
 */
public class Income {
    private int incomeId;
    private int userId;
    private String title;
    private double amount;
    private Date incomeDate;
    private String description;

    // Constructors
    public Income() {}

    public Income(int incomeId, int userId, String title, double amount, Date incomeDate, String description) {
        this.incomeId = incomeId;
        this.userId = userId;
        this.title = title;
        this.amount = amount;
        this.incomeDate = incomeDate;
        this.description = description;
    }

    // Getters and Setters
    public int getIncomeId() {
        return incomeId;
    }

    public void setIncomeId(int incomeId) {
        this.incomeId = incomeId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public double getAmount() {
        return amount;
    }

    public void setAmount(double amount) {
        this.amount = amount;
    }

    public Date getIncomeDate() {
        return incomeDate;
    }

    public void setIncomeDate(Date incomeDate) {
        this.incomeDate = incomeDate;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    @Override
    public String toString() {
        return "Income{" +
                "incomeId=" + incomeId +
                ", userId=" + userId +
                ", title='" + title + '\'' +
                ", amount=" + amount +
                ", incomeDate=" + incomeDate +
                ", description='" + description + '\'' +
                '}';
    }
}
