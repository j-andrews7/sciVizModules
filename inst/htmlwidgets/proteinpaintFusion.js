// The gene-fusion view of ProteinPaint (St. Jude; https://proteinpaint.stjude.org),
// drawn with ProteinPaint's own client. That client is not bundled with the
// package: it is loaded from the chosen ProteinPaint server the first time a
// view is drawn, once per server and page, and every widget on the page waits
// on the same load.
(function () {
    // One promise per host, shared by every widget on the page.
    var loads = {};

    function loadProteinPaint(host) {
        if (!loads[host]) {
            loads[host] = new Promise(function (resolve, reject) {
                var script = document.createElement("script");
                script.src = host + "/bin/proteinpaint.js";
                script.async = true;
                script.onload = function () {
                    if (typeof window.runproteinpaint === "function") {
                        resolve();
                    } else {
                        delete loads[host];
                        reject(new Error("the script did not define runproteinpaint()"));
                    }
                };
                script.onerror = function () {
                    // Forget the failure, so the next render tries again.
                    delete loads[host];
                    reject(new Error("the script could not be loaded"));
                };
                document.head.appendChild(script);
            });
        }
        return loads[host];
    }

    function showMessage(el, text) {
        el.innerHTML = "";
        var note = document.createElement("div");
        note.className = "sci-proteinpaint-fusion-message";
        note.setAttribute("role", "status");
        note.textContent = text;
        el.appendChild(note);
    }

    HTMLWidgets.widget({
        name: "proteinpaintFusion",
        type: "output",

        factory: function (el, width, height) {
            // A render superseded by a newer one before the client loaded draws nothing.
            var current = 0;

            return {
                renderValue: function (x) {
                    var mine = ++current;
                    el.classList.add("sci-proteinpaint-fusion");
                    // The view can be wider than a narrow layout.
                    el.style.overflowX = "auto";

                    if (!x.text) {
                        showMessage(el, x.message || "No fusion to show.");
                        return;
                    }

                    el.innerHTML = "";
                    var holder = document.createElement("div");
                    holder.className = "sci-proteinpaint-fusion-holder";
                    el.appendChild(holder);

                    loadProteinPaint(x.host).then(
                        function () {
                            if (mine !== current) {
                                return;
                            }
                            // ProteinPaint reports a bad fusion text (an unknown
                            // isoform, say) inside the holder itself.
                            // Called inside a promise, so an error it throws
                            // at once is shown like one it reports later.
                            return new Promise(function (resolve) { resolve(window.runproteinpaint({
                                host: x.host,
                                holder: holder,
                                noheader: true,
                                nobox: 1,
                                parseurl: false,
                                genome: x.genome,
                                genefusion: { text: x.text, positionType: x.positionType }
                            })); }).catch(function (err) {
                                if (mine === current && !holder.querySelector("svg")) {
                                    showMessage(el, "ProteinPaint could not draw this fusion: " +
                                        (err && err.message ? err.message : String(err)));
                                }
                            });
                        },
                        function (err) {
                            if (mine === current) {
                                showMessage(el, "ProteinPaint could not be loaded from " + x.host + " (" +
                                    err.message + "). The fusion view needs a connection to that server.");
                            }
                        }
                    );
                },

                resize: function (width, height) {
                    // ProteinPaint sizes its own view.
                }
            };
        }
    });
})();
