
document.addEventListener("DOMContentLoaded", function () {

    
    window.copyEventLink = function () {

        const shareUrl = document.getElementById("eventShareUrl");
        const message = document.getElementById("copyMessage");

        if (!shareUrl || !message) {
            return;
        }

        const url = shareUrl.value;

        
        if (navigator.clipboard && window.isSecureContext) {

            navigator.clipboard.writeText(url)
                .then(function () {
                    showMessage(message, "Event link copied successfully!");
                })
                .catch(function () {
                    fallbackCopy(shareUrl, message);
                });

        } else {
            fallbackCopy(shareUrl, message);
        }
    };


    function fallbackCopy(shareUrl, message) {

        shareUrl.focus();
        shareUrl.select();
        shareUrl.setSelectionRange(0, 99999);

        try {
            const copied = document.execCommand("copy");

            if (copied) {
                showMessage(message, "Event link copied successfully!");
            } else {
                showMessage(message, "Please copy the event link manually.");
            }

        } catch (error) {
            showMessage(message, "Please copy the event link manually.");
        }
    }


    function showMessage(element, text) {

        element.textContent = text;
        element.style.display = "block";

        setTimeout(function () {
            element.style.display = "none";
        }, 3000);
    }


    const whatsappButton = document.getElementById("whatsappShare");

    if (whatsappButton) {

        whatsappButton.addEventListener("click", function (event) {

            const shareUrl = document.getElementById("eventShareUrl");

            if (!shareUrl) {
                event.preventDefault();
                return;
            }

            const message = "Check out this event: " + shareUrl.value;

            whatsappButton.href =
                "https://wa.me/?text=" + encodeURIComponent(message);

        });
    }

});
