function getAccessToken() {
    return sessionStorage.getItem("idToken");
}


async function loadCart() {
    const cartContainer = document.getElementById("cart-items");

    if (!CONFIG.API_BASE_URL) {
        cartContainer.innerHTML =
            "<p>API configuration is pending. Your cart will be available after AWS deployment.</p>";
        updateTotal(0);
        return;
    }

    const token = getAccessToken();

    if (!token) {
        cartContainer.innerHTML =
            '<p>Please <a href="login.html">login</a> to view your cart.</p>';
        updateTotal(0);
        return;
    }

    try {
        const response = await fetch(`${CONFIG.API_BASE_URL}/cart`, {
            method: "GET",
            headers: {
                "Content-Type": "application/json",
                "Authorization": token
            }
        });

        if (!response.ok) {
            throw new Error(`Cart API error: ${response.status}`);
        }

        const data = await response.json();
        const items = data.cart_items || [];

        if (items.length === 0) {
            cartContainer.innerHTML = "<p>Your cart is empty.</p>";
            updateTotal(0);
            return;
        }

        cartContainer.innerHTML = items.map(item => `
            <div class="cart-item">
                <div>
                    <h3>${escapeHTML(item.name)}</h3>
                    <p>Product ID: ${escapeHTML(item.product_id)}</p>
                    <p>Price: ₹${Number(item.price).toFixed(2)}</p>
                    <p>Quantity: ${Number(item.quantity)}</p>
                </div>

                <div class="cart-item-subtotal">
                    <strong>
                        ₹${Number(item.subtotal).toFixed(2)}
                    </strong>
                </div>
            </div>
        `).join("");

        updateTotal(data.total || 0);

    } catch (error) {
        console.error("Unable to load cart:", error);

        cartContainer.innerHTML =
            "<p>Unable to load your cart. Please try again.</p>";
    }
}


function updateTotal(total) {
    document.getElementById("cart-total").textContent =
        Number(total).toFixed(2);
}


function escapeHTML(value) {
    return String(value).replace(/[&<>"']/g, character => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[character]);
}


document.addEventListener("DOMContentLoaded", loadCart);