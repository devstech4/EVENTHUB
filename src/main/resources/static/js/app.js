
document.addEventListener("DOMContentLoaded", function () {

    const searchInput = document.getElementById("eventSearch");

    const categorySelect = document.getElementById("eventCategory");

    const searchButton = document.getElementById("searchButton");

    const eventItems = document.querySelectorAll(".event-item");

    const noEvents = document.getElementById("noEvents");


    function searchEvents() {

        const searchText = searchInput.value.toLowerCase().trim();

        const selectedCategory = categorySelect.value;

        let visibleCount = 0;


        eventItems.forEach(function (event) {

            const eventName = event.dataset.name.toLowerCase();

            const eventCategory = event.dataset.category;

            const matchesName = eventName.includes(searchText);

            const matchesCategory =
                selectedCategory === "all" ||
                eventCategory === selectedCategory;


            if (matchesName && matchesCategory) {

                event.classList.remove("d-none");

                visibleCount++;

            } else {

                event.classList.add("d-none");

            }

        });


        if (visibleCount === 0) {

            noEvents.classList.remove("d-none");

        } else {

            noEvents.classList.add("d-none");

        }

    }


    searchButton.addEventListener("click", searchEvents);


    searchInput.addEventListener("input", searchEvents);


    categorySelect.addEventListener("change", searchEvents);

});
