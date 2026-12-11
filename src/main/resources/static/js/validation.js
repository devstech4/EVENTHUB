
document.addEventListener("DOMContentLoaded", function () {

    const form = document.getElementById("registerForm");

    if (!form) {
        return;
    }

    form.addEventListener("submit", function (event) {

        const fullName = document.getElementById("fullName").value.trim();

        const password = document.getElementById("password").value;

		
        if (fullName.length === 0) {

            event.preventDefault();

            alert("Please enter your full name.");

            return;
        }

		
        if (password.length < 8) {

            event.preventDefault();

            alert("Password must contain at least 8 characters.");

            return;
        }



        if (password.length > 72) {

            event.preventDefault();

            alert("Password cannot exceed 72 characters.");

            return;
        }

    });

});
