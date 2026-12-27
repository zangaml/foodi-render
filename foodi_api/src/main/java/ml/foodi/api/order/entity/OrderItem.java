package ml.foodi.api.order.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "order_items")
public class OrderItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private FoodOrder order;

    @Column(nullable = false)
    private Long menuItemId;

    @Column(nullable = false, length = 150)
    private String itemName;

    @Column(nullable = false)
    private Long unitPrice;

    @Column(nullable = false)
    private Integer quantity;

    @Column(nullable = false)
    private Long subtotal;

    public Long getId() { return id; }
    public FoodOrder getOrder() { return order; }
    public Long getMenuItemId() { return menuItemId; }
    public String getItemName() { return itemName; }
    public Long getUnitPrice() { return unitPrice; }
    public Integer getQuantity() { return quantity; }
    public Long getSubtotal() { return subtotal; }

    public void setOrder(FoodOrder order) { this.order = order; }
    public void setMenuItemId(Long id) { this.menuItemId = id; }
    public void setItemName(String name) { this.itemName = name; }
    public void setUnitPrice(Long price) { this.unitPrice = price; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    public void setSubtotal(Long subtotal) { this.subtotal = subtotal; }
}
