package ml.foodi.api.cart.entity;

import jakarta.persistence.*;
import ml.foodi.api.menu.entity.MenuItem;

@Entity
@Table(name = "cart_items")
public class CartItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "cart_id", nullable = false)
    private Cart cart;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "menu_item_id", nullable = false)
    private MenuItem menuItem;

    @Column(nullable = false)
    private Integer quantity;

    public Long getId() { return id; }
    public Cart getCart() { return cart; }
    public MenuItem getMenuItem() { return menuItem; }
    public Integer getQuantity() { return quantity; }

    public void setCart(Cart cart) { this.cart = cart; }
    public void setMenuItem(MenuItem menuItem) { this.menuItem = menuItem; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
}
