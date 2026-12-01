
function getCheckoutToken() {
    return sessionStorage.getItem("idToken");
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

        summary.textContent =
            `${items.length} product item(s) ready for checkout.`;

    } catch (error) {
        console.error(error);
        summary.textContent = "Unable to load your order summary.";
    }
}


// Place order
async function placeOrder(event) {
    event.preventDefault();

    const message = document.getElementById("checkout-message");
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

    try {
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
            throw new Error(result.message || "Order submission failed.");
        }

        message.textContent =
            `Order submitted! Order ID: ${result.order_id}. Status: ${result.status}`;

    } catch (error) {
        console.error("Checkout failed:", error);
        message.textContent = error.message;
    }
}


// Initialize checkout page
document.addEventListener("DOMContentLoaded", () => {
    loadCheckoutSummary();

    document.getElementById("checkout-form")
        .addEventListener("submit", placeOrder);
});
