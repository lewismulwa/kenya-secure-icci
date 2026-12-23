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

// ICCI PERSONNEL NAVIGATION
document.addEventListener("DOMContentLoaded", () => {
    const links = document.querySelectorAll(".sidebar nav a");

    links.forEach(link => {
        if (link.textContent.trim().includes("Personnel")) {
            link.addEventListener("click", event => {
                event.preventDefault();

                const panel = document.querySelector(".right-column .panel");

                if (panel) {
                    panel.scrollIntoView({
                        behavior: "smooth",
                        block: "center"
                    });

                    panel.style.outline = "2px solid #00ed78";

                    setTimeout(() => {
                        panel.style.outline = "";
                    }, 1800);
                }
            });
        }
    });
});

// ICCI LIVE PERSONNEL DATABASE INTEGRATION
document.addEventListener("DOMContentLoaded", async () => {
    const panel = document.querySelector(".right-column .panel");
    const counter = document.getElementById("personnel");

    if (!panel) return;

    const empty = panel.querySelector(".empty");

    try {
        const response = await fetch("/api/personnel");
        if (!response.ok) throw new Error("Personnel API unavailable");

        const data = await response.json();

        if (counter) {
            counter.textContent = data.total ?? 0;
        }

        if (!empty) return;

        empty.innerHTML = "";

        if (!data.personnel || data.personnel.length === 0) {
            empty.textContent = "No personnel records found. Add personnel to Supabase to display them here.";
            return;
        }

        const table = document.createElement("table");
        table.style.cssText = "width:100%;border-collapse:collapse;text-align:left;font-size:12px";

        const headers = [
            "Personnel No.",
            "Full Name",
            "Department",
            "Phone",
            "Status"
        ];

        const thead = document.createElement("thead");
        const headerRow = document.createElement("tr");

        headers.forEach(label => {
            const th = document.createElement("th");
            th.textContent = label;
            th.style.cssText = "padding:12px 8px;color:#35d49a;border-bottom:1px solid #17432e";
            headerRow.appendChild(th);
        });

        thead.appendChild(headerRow);
        table.appendChild(thead);

        const tbody = document.createElement("tbody");

        data.personnel.forEach(person => {
            const row = document.createElement("tr");

            [
                person.personnel_number,
                person.full_name,
                person.department,
                person.phone,
                person.status
            ].forEach(value => {
                const td = document.createElement("td");
                td.textContent = value || "—";
                td.style.cssText = "padding:12px 8px;border-bottom:1px solid #123526;color:#c4d5cb";
                row.appendChild(td);
            });

            tbody.appendChild(row);
        });

        table.appendChild(tbody);
        empty.appendChild(table);

    } catch (error) {
        console.error("Personnel integration error:", error);
        if (empty) empty.textContent = "Unable to load personnel records. Check database connection.";
    }
});
