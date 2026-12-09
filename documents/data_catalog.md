# **Data Dictionary for Gold Layer**

## **Overview**
The gold layer presents data in business terms and is organized to serve analytics and reporting. 
It is made up of dimension tables and fact table that capture specific business metrics.
---

### **1. gold.fact_sales**

#### **Purpose**
Contains sales transaction data used for analysis.


| **column_name** | **data_type** |                                  **description**                                                |
|-----------------|---------------|-------------------------------------------------------------------------------------------------|
| order_number    |  NVARCHAR(50) | Alphanumeric code that identifies each sales order uniquely (e.g.,'SO12345').                   |
| product_key     |  INT          | Surrogate key that connects the order to the product dimension table.                           |
| customer_key    |  INT          | Surrogate key that connects the order to the customer dimension table.                          |
| order_date      |  DATE         | The date the customer placed the order.                                                         |
| shipping_date   |  DATE         | The date the order was sent out to the customer.                                                |
| due_date        |  DATE         | The deadline for paying for the order.                                                          |
| sales_amount    |  INT          | The total sale value calculated as the result of quantity * price.                              |
| quantity        |  INT          | The number of product units ordered on the line item.                                           |        
| price           |  INT          | The cost of one unit of the product.                                                            |

---

### **2. gold.dim_customers**

#### **Purpose**
Holds customer information supplemented with demographic and location data.


| **column_name** | **data_type** |                                  **description**                                                |
|-----------------|---------------|-------------------------------------------------------------------------------------------------|
| customer_key    |  INT          | Surrogate key that gives every customer row in the dimension its own unique identity.           |
| customer_id     |  INT          | Numeric code that identifies each customer.                                                     |
| customer_number |  NVARCHAR(50) | Alphanumeric reference code used to looking up and tracking the customer.                       |
| first_name      |  NVARCHAR(50) | The customer's given name, as it appears in the system.                                         |
| last_name       |  NVARCHAR(50) | The customer's family name or surname.                                                          |
| birth_date      |  DATE         | The customer's birth date, written as YYYY-MM-DD.                                               |
| age             |  TINYINT      | The customer's age.                                                                             |
| country         |  NVARCHAR(50) | The country the customer resides in (e.g., 'Germany').                                          |
| marital_status  |  NVARCHAR(50) | The customer's marital status (e.g., 'Married', 'Single').                                      |
| gender          |  NVARCHAR(50) | The customer's gender (e.g., 'Female', 'Male' or 'n/a').                                        |  
| creation_date   |  DATE         | The point in time when the customer's record was first entered into the system.                 |

---

### **1. gold.dim_products**

#### **Purpose**
Fetches data on the products and their details.

| **column_name**   | **data_type** |                                  **description**                                              |
|-------------------|---------------|-----------------------------------------------------------------------------------------------|
| product_key       |  INT          | Surrogate key that gives every product row in the dimension its own unique identity.          |
| product_id        |  INT          | Internal code for tracking and referring to the product.                                      |
| product_number    |  NVARCHAR(50) | Alphanumeric product code with a set structure, commonly used for inventory or categorization.|
| product_name      |  NVARCHAR(50) | descriptive label for the product that includes details like type, color and size.            |
| category_id       |  NVARCHAR(50) | code for the product's category that ties it to its top-level classification.                 |
| category_name     |  NVARCHAR(50) | The general group the product falls into (e.g., 'Bikes', 'Components)'.                       |
| sub_category_name |  NVARCHAR(50) | A narrower grouping within the category, such as the product type.                            |
| maintenance       |  NVARCHAR(50) | A flag showing if the product needs maintenance (e.g., 'Yes', 'No').                          |
| product_cost      |  INT          | The product's base cost, expressed in monetary units.                                         |
| product_line      |  NVARCHAR(50) | Product line or series the product belongs to (e.g., 'Road', 'Mountain').                     |
| product_start_date|  DATE         | Date the product became available for sale or use.                                            |
