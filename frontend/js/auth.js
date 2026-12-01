
const COGNITO_ENDPOINT =
    `https://cognito-idp.${CONFIG.AWS_REGION}.amazonaws.com/`;

async function cognitoRequest(target, body) {
    const response = await fetch(COGNITO_ENDPOINT, {
        method: "POST",
        headers: {
            "Content-Type": "application/x-amz-json-1.1",
            "X-Amz-Target": `AWSCognitoIdentityProviderService.${target}`
        },
        body: JSON.stringify(body)
    });

    const result = await response.json();

    if (!response.ok) {
        throw new Error(result.message || "Authentication request failed.");
    }

    return result;
}


// Signup
async function signup(event) {
    event.preventDefault();

    const message = document.getElementById("signup-message");
    const name = document.getElementById("name").value.trim();
    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value;

    try {
        const result = await cognitoRequest("SignUp", {
            ClientId: CONFIG.COGNITO_CLIENT_ID,
            Username: email,
            Password: password,
            UserAttributes: [
                { Name: "email", Value: email },
                { Name: "name", Value: name }
            ]
        });

        if (result.UserConfirmed) {
            message.textContent = "Account created. You can now log in.";
            return;
        }

        sessionStorage.setItem("pendingSignupEmail", email);

        document.getElementById("signup-form").hidden = true;
        document.getElementById("confirmation-section").hidden = false;

        message.textContent =
            "Account created. Check your email for the verification code.";

    } catch (error) {
        message.textContent = error.message;
    }
}


// Confirm signup email
async function confirmSignup(event) {
    event.preventDefault();

    const message = document.getElementById("signup-message");
    const email = sessionStorage.getItem("pendingSignupEmail");
    const code = document.getElementById("confirmation-code").value.trim();

    if (!email) {
        message.textContent = "Signup session not found. Please register again.";
        return;
    }

    try {
        await cognitoRequest("ConfirmSignUp", {
            ClientId: CONFIG.COGNITO_CLIENT_ID,
            Username: email,
            ConfirmationCode: code
        });

        sessionStorage.removeItem("pendingSignupEmail");

        message.textContent =
            "Email verified successfully! You can now log in.";

        document.getElementById("confirmation-form").hidden = true;

    } catch (error) {
        message.textContent = error.message;
    }
}


// Login
async function login(event) {
    event.preventDefault();

    const message = document.getElementById("login-message");
    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value;

    try {
        const result = await cognitoRequest("InitiateAuth", {
            AuthFlow: "USER_PASSWORD_AUTH",
            ClientId: CONFIG.COGNITO_CLIENT_ID,
            AuthParameters: {
                USERNAME: email,
                PASSWORD: password
            }
        });

        if (!result.AuthenticationResult) {
            throw new Error("Additional authentication is required.");
        }

        sessionStorage.setItem(
            "accessToken",
            result.AuthenticationResult.AccessToken
        );

        sessionStorage.setItem(
            "idToken",
            result.AuthenticationResult.IdToken
        );

        // Decode the JWT payload safely
        const tokenPayload =
            result.AuthenticationResult.IdToken.split(".")[1];

        const normalizedPayload = tokenPayload
            .replace(/-/g, "+")
            .replace(/_/g, "/");

        const payload = JSON.parse(
            atob(normalizedPayload.padEnd(
                Math.ceil(normalizedPayload.length / 4) * 4,
                "="
            ))
        );

        sessionStorage.setItem("userId", payload.sub);

        message.textContent = "Login successful!";

        window.location.href = "products.html";

    } catch (error) {
        message.textContent = error.message;
    }
}


// Logout
function logout() {
    sessionStorage.clear();
    window.location.href = "login.html";
}


// Initialize authentication forms
document.addEventListener("DOMContentLoaded", () => {
    const signupForm = document.getElementById("signup-form");
    const confirmationForm =
        document.getElementById("confirmation-form");
    const loginForm = document.getElementById("login-form");

    if (signupForm) {
        signupForm.addEventListener("submit", signup);
    }

    if (confirmationForm) {
        confirmationForm.addEventListener("submit", confirmSignup);
    }

    if (loginForm) {
        loginForm.addEventListener("submit", login);
    }
});

