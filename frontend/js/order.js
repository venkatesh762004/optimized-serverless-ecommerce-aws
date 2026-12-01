
function getOrderToken() {
    return sessionStorage.getItem("idToken");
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

async function trackOrder(event) {
    event.preventDefault();

    const orderId = document.getElementById("order-id").value.trim();
    const message = document.getElementById("tracking-message");
    const details = document.getElementById("order-details");
    const information = document.getElementById("order-information");
    const button = event.submitter;

    details.hidden = true;
    information.innerHTML = "";

    if (!CONFIG.API_BASE_URL) {
        message.textContent = "API configuration is pending.";
        return;
    }

    const token = getOrderToken();

    if (!token) {
        message.textContent = "Please login before tracking your order.";
        return;
    }

    if (!orderId) {
        message.textContent = "Please enter a valid Order ID.";
        return;
    }

    try {
        button.disabled = true;
        message.textContent = "Retrieving your order...";

        const response = await fetch(
            `${CONFIG.API_BASE_URL}/orders?order_id=${encodeURIComponent(orderId)}`,
            {
                method: "GET",
                headers: {
                    "Authorization": token
                }
            }
        );

        const result = await response.json();

        if (!response.ok) {
            throw new Error(result.message || "Unable to retrieve order.");
        }

        const order = result.order;

        const itemsHTML = (order.items || []).map(item => `
            <div class="checkout-item">
                <h3>${escapeHTML(item.name)}</h3>
                <p>Quantity: ${Number(item.quantity)}</p>
                <p>Price: ₹${Number(item.price).toFixed(2)}</p>
                <p>Subtotal: ₹${Number(item.subtotal).toFixed(2)}</p>
            </div>
        `).join("");

        information.innerHTML = `
            <p><strong>Order ID:</strong> ${escapeHTML(order.order_id)}</p>
            <p><strong>Status:</strong> ${escapeHTML(order.status)}</p>
            <p><strong>Total:</strong> ₹${Number(order.total).toFixed(2)}</p>
            <p><strong>Delivery Address:</strong>
                ${escapeHTML(order.delivery_address)}
            </p>
            <h3>Items</h3>
            ${itemsHTML}
        `;

        details.hidden = false;
        message.textContent = "Order details retrieved successfully.";

    } catch (error) {
        console.error("Order tracking error:", error);
        message.textContent = error.message;

    } finally {
        button.disabled = false;
    }
}

document.addEventListener("DOMContentLoaded", () => {
    document.getElementById("tracking-form")
        .addEventListener("submit", trackOrder);
});
