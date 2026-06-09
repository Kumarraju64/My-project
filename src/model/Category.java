package model;

/**
 * Model class representing a Category in the system.
 * It can be a global system-wide category (userId is null) 
 * or a user-defined custom category (userId is populated).
 */
public class Category {
    private int categoryId;
    private String categoryName;
    private Integer userId; // Nullable

    // Constructors
    public Category() {}

    public Category(int categoryId, String categoryName, Integer userId) {
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.userId = userId;
    }

    // Getters and Setters
    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    @Override
    public String toString() {
        return "Category{" +
                "categoryId=" + categoryId +
                ", categoryName='" + categoryName + '\'' +
                ", userId=" + userId +
                '}';
    }
}
