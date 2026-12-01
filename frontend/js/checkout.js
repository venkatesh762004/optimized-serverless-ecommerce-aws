
function getCheckoutToken() {
    return sessionStorage.getItem("idToken");
}


// Format price in Indian Rupees
function formatPrice(amount) {
    return new Intl.NumberFormat("en-IN", {
        style: "currency",
        currency: "INR"
    }).format(Number(amount) || 0);
}


// Prevent HTML injection
function escapeHTML(value) {
    return String(value).replace(/[&<>"']/g, character => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[character]);
}


// Load cart summary
async function loadCheckoutSummary() {
    const summary = document.getElementById("checkout-items");
    const token = getCheckoutToken();

    if (!CONFIG.API_BASE_URL) {
        summary.textContent = "API configuration is pending.";
        return;
    }

    if (!token) {
        summary.innerHTML =
            'Please <a href="login.html">login</a> to continue.';
        return;
    }

    try {
        const response = await fetch(`${CONFIG.API_BASE_URL}/cart`, {
            method: "GET",
            headers: {
                "Authorization": token
            }
        });

        if (!response.ok) {
            throw new Error("Unable to retrieve cart.");
        }

        const data = await response.json();
        const items = data.cart_items || [];

        if (!items.length) {
            summary.textContent = "Your cart is empty.";
            return;
        }

        const itemHTML = items.map(item => `
            <div class="checkout-item">
                <h3>${escapeHTML(item.name)}</h3>
                <p>Price: ${formatPrice(item.price)}</p>
                <p>Quantity: ${Number(item.quantity)}</p>
                <p>Subtotal: ${formatPrice(item.subtotal)}</p>
            </div>
        `).join("");

        summary.innerHTML = `
            ${itemHTML}
            <h3>Order Total: ${formatPrice(data.total)}</h3>
        `;

    } catch (error) {
        console.error("Checkout summary error:", error);
        summary.textContent = "Unable to load your order summary.";
    }
}


// Place order
async function placeOrder(event) {
    event.preventDefault();

    const message = document.getElementById("checkout-message");
    const form = document.getElementById("checkout-form");
    const submitButton = form.querySelector('[type="submit"]');

    const token = getCheckoutToken();
    const address = document.getElementById("address").value.trim();

    if (!CONFIG.API_BASE_URL) {
        message.textContent = "API configuration is pending.";
        return;
    }

    if (!token) {
        message.textContent = "Please login before placing an order.";
        return;
    }

    if (!address) {
        message.textContent = "Please enter your delivery address.";
        return;
    }

    if (submitButton.disabled) {
        return;
    }

    try {
        submitButton.disabled = true;
        message.textContent = "Submitting your order...";

        // Retrieve authenticated customer's cart
        const cartResponse = await fetch(`${CONFIG.API_BASE_URL}/cart`, {
            method: "GET",
            headers: {
                "Authorization": token
            }
        });

        if (!cartResponse.ok) {
            throw new Error("Unable to retrieve cart.");
        }

        const cartData = await cartResponse.json();
        const cartItems = cartData.cart_items || [];

        if (!cartItems.length) {
            throw new Error("Your cart is empty.");
        }

        const orderItems = cartItems.map(item => ({
            product_id: item.product_id,
            quantity: Number(item.quantity)
        }));

        // Submit order to Orders Lambda
        const response = await fetch(`${CONFIG.API_BASE_URL}/orders`, {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                "Authorization": token
            },
            body: JSON.stringify({
                items: orderItems,
                delivery_address: address
            })
        });

        const result = await response.json();

        if (!response.ok) {
            throw new Error(
                result.message || "Order submission failed."
            );
        }

       message.innerHTML = `
    <p>Order submitted successfully!</p>
    <p>Order ID: ${escapeHTML(result.order_id)}</p>
    <p>Total: ${formatPrice(result.total)}</p>
    <p>Status: ${escapeHTML(result.status)}</p>
    <a href="order.html">Track Your Order</a>
`;

    } catch (error) {
        console.error("Checkout failed:", error);
        message.textContent = error.message;

    } finally {
        submitButton.disabled = false;
    }
}


// Initialize checkout page
document.addEventListener("DOMContentLoaded", () => {
    loadCheckoutSummary();

    document.getElementById("checkout-form")
        .addEventListener("submit", placeOrder);
});
