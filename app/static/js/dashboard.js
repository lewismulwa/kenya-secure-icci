document.addEventListener("DOMContentLoaded", () => {
    const clock = document.getElementById("clock");

    function updateClock() {
        if (clock) {
            clock.textContent = new Intl.DateTimeFormat("en-KE", {
                timeZone: "Africa/Nairobi",
                dateStyle: "medium",
                timeStyle: "medium"
            }).format(new Date());
        }
    }

    updateClock();
    setInterval(updateClock, 1000);

    if (typeof L !== "undefined") {
        const map = L.map("map").setView([-1.286389, 36.817223], 12);

        L.circleMarker([-1.286389, 36.817223], {
            radius: 9,
            color: "#00ed78",
            fillColor: "#00ed78",
            fillOpacity: 0.8
        }).addTo(map).bindPopup("Nairobi reference location");

        const notice = L.control({ position: "topright" });

        notice.onAdd = function () {
            const div = L.DomUtil.create("div");
            div.textContent = "BASE MAP PROVIDER NOT CONFIGURED";
            div.style.cssText =
                "background:#07130f;color:#00ed78;padding:9px;font-size:11px;border:1px solid #17432e";
            return div;
        };

        notice.addTo(map);
        setTimeout(() => map.invalidateSize(), 300);
    }
});

fetch("/api/health")
    .then(response => response.json())
    .then(data => console.info("ICCI backend:", data.status))
    .catch(() => console.warn("Backend unavailable"));
