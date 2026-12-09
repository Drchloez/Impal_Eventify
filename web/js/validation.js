/* ============================================================
 * validation.js - Validasi form Registrasi & Login Eventify (Regular Expression)
 * ============================================================ */

var EventifyValidation = (function () {

    // ---------- 1. POLA REGEX ----------
    var PATTERNS = {
        // 3-100 karakter; hanya huruf, dipisah spasi / titik / apostrof / strip
        name: /^(?=.{3,100}$)[A-Za-z]+(?:[ .'-]+[A-Za-z]+)*\.?$/,

        // local-part: huruf/angka, boleh dipisah satu . _ % + - (tidak boleh diawali/diakhiri/berurutan)
        // domain    : label huruf/angka/strip, diakhiri TLD minimal 2 huruf
        email: /^(?=.{6,100}$)[A-Za-z0-9]+(?:[._%+-][A-Za-z0-9]+)*@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)*\.[A-Za-z]{2,}$/,

        // Nomor telepon: 10-14 digit angka, diawali 08, 62, atau +62
        phone: /^(?:\+62|62|0)[0-9]{9,13}$/,

        // 6+ karakter, minimal 1 huruf besar
        password: /^(?=.*[A-Z]).{6,64}$/
    };

    // Checklist kriteria password (horizontal row)
    var PASSWORD_RULES = [
        {
            id: "len",
            label: "Minimal 6 karakter",
            test: function (v) { return v.length >= 6 && v.length <= 64; }
        },
        {
            id: "upper",
            label: "Huruf besar",
            test: function (v) { return /[A-Z]/.test(v); }
        }
    ];

    var MESSAGES = {
        name:     "Nama 3-100 karakter, hanya huruf (boleh spasi, titik, apostrof, strip). Angka & simbol lain tidak boleh.",
        email:    "Format email tidak valid. Contoh: nama@domain.com",
        phone:    "Format nomor telepon tidak valid. Contoh: 081234567890 (10-14 digit angka).",
        password: "Password minimal 6 karakter dan harus mengandung minimal 1 huruf besar.",
        confirm:  "Konfirmasi password tidak sama dengan password.",
        empty:    "Kolom ini wajib diisi."
    };

    // ---------- 2. NORMALISASI ----------
    function normalizeName(value) {
        return value ? value.replace(/\s+/g, " ").trim() : "";
    }

    function normalizePhone(value) {
        return value ? value.replace(/[\s-]+/g, "").trim() : "";
    }

    // ---------- 3. VALIDATOR PER FIELD ----------
    function validateName(value) {
        var v = normalizeName(value);
        if (v === "") return MESSAGES.empty;
        return PATTERNS.name.test(v) ? "" : MESSAGES.name;
    }

    function validateEmail(value) {
        var v = value ? value.trim() : "";
        if (v === "") return MESSAGES.empty;
        return PATTERNS.email.test(v) ? "" : MESSAGES.email;
    }

    function validatePhone(value) {
        var v = normalizePhone(value);
        // phone opsional – boleh kosong
        if (v === "") return "";
        return PATTERNS.phone.test(v) ? "" : MESSAGES.phone;
    }

    function validatePassword(value) {
        if (!value || value === "") return MESSAGES.empty;
        return PATTERNS.password.test(value) ? "" : MESSAGES.password;
    }

    function validateConfirm(password, confirm) {
        if (!confirm || confirm === "") return MESSAGES.empty;
        return password === confirm ? "" : MESSAGES.confirm;
    }

    // ---------- 4. TAMPILAN ERROR & STATUS ----------
    function showError(input, message) {
        if (!input) return;
        var box = document.getElementById(input.id + "-error");
        if (box) {
            box.textContent = message;
        }
        if (message !== "") {
            input.classList.add("is-invalid");
            input.classList.remove("is-valid");
            input.setAttribute("aria-invalid", "true");
        } else {
            input.classList.remove("is-invalid");
            if (input.value.trim() !== "") {
                input.classList.add("is-valid");
            } else {
                input.classList.remove("is-valid");
            }
            input.setAttribute("aria-invalid", "false");
        }
    }

    function updatePasswordChecklist(value) {
        var val = value || "";
        PASSWORD_RULES.forEach(function (rule) {
            var li = document.getElementById("rule-" + rule.id);
            if (li) {
                var ok = rule.test(val);
                var icon = li.querySelector(".icon");
                var label = li.querySelector(".label");

                if (ok) {
                    li.classList.add("ok");
                    li.style.color = "#2bb673";
                    if (icon) {
                        icon.textContent = "✓";
                        icon.style.color = "#2bb673";
                        icon.style.fontWeight = "bold";
                    }
                    if (label) {
                        label.style.color = "#2bb673";
                    }
                } else {
                    li.classList.remove("ok");
                    li.style.color = "#888888";
                    if (icon) {
                        icon.textContent = "×";
                        icon.style.color = "#888888";
                        icon.style.fontWeight = "normal";
                    }
                    if (label) {
                        label.style.color = "#888888";
                    }
                }
            }
        });
    }

    // ---------- 5. PASANG KE REGISTER FORM ----------
    function attachRegisterForm(form) {
        if (!form) return;

        var f = {
            name:     form.elements["name"] || document.getElementById("name"),
            email:    form.elements["email"] || document.getElementById("email"),
            phone:    form.elements["phone"] || document.getElementById("phone"),
            password: form.elements["password"] || document.getElementById("password"),
            confirm:  form.elements["confirmPassword"] || document.getElementById("confirmPassword")
        };

        var successEl = document.getElementById("form-success");
        var isSubmitting = false;

        function clearSuccess() {
            if (successEl) {
                successEl.textContent = "";
                successEl.style.display = "none";
            }
            isSubmitting = false;
        }

        function checkField(input, validator) {
            if (!input) return;
            if (!input.classList.contains("is-invalid") && !input.classList.contains("is-valid")) {
                return;
            }
            showError(input, validator(input.value));
        }

        // Checklist awal dalam keadaan default (silang abu-abu)
        updatePasswordChecklist("");

        // Full Name
        if (f.name) {
            f.name.addEventListener("blur", function () {
                clearSuccess();
                showError(f.name, validateName(f.name.value));
            });
            f.name.addEventListener("input", function () {
                clearSuccess();
                checkField(f.name, validateName);
            });
        }

        // Email
        if (f.email) {
            f.email.addEventListener("blur", function () {
                clearSuccess();
                showError(f.email, validateEmail(f.email.value));
            });
            f.email.addEventListener("input", function () {
                clearSuccess();
                checkField(f.email, validateEmail);
            });
        }

        // Phone
        if (f.phone) {
            f.phone.addEventListener("blur", function () {
                clearSuccess();
                showError(f.phone, validatePhone(f.phone.value));
            });
            f.phone.addEventListener("input", function () {
                clearSuccess();
                checkField(f.phone, validatePhone);
            });
        }

        // Password live checklist & validation
        if (f.password) {
            function onPasswordChange() {
                clearSuccess();
                updatePasswordChecklist(f.password.value);
                if (f.password.classList.contains("is-invalid") || f.password.classList.contains("is-valid")) {
                    showError(f.password, validatePassword(f.password.value));
                }
                if (f.confirm && f.confirm.value !== "") {
                    showError(f.confirm, validateConfirm(f.password.value, f.confirm.value));
                }
            }

            f.password.addEventListener("input", onPasswordChange);
            f.password.addEventListener("keyup", onPasswordChange);
            f.password.addEventListener("change", onPasswordChange);

            f.password.addEventListener("blur", function () {
                clearSuccess();
                showError(f.password, validatePassword(f.password.value));
            });
        }

        // Confirm Password
        if (f.confirm) {
            f.confirm.addEventListener("input", function () {
                clearSuccess();
                if (f.confirm.classList.contains("is-invalid") || f.confirm.classList.contains("is-valid")) {
                    showError(f.confirm, validateConfirm(f.password ? f.password.value : "", f.confirm.value));
                }
            });
            f.confirm.addEventListener("blur", function () {
                clearSuccess();
                showError(f.confirm, validateConfirm(f.password ? f.password.value : "", f.confirm.value));
            });
        }

        // Event listener saat submit (tombol Create Account ditekan)
        form.addEventListener("submit", function (event) {
            event.preventDefault(); // hentikan pengiriman instan

            if (isSubmitting) return;

            var nameMsg  = f.name ? validateName(f.name.value) : "";
            var emailMsg = f.email ? validateEmail(f.email.value) : "";
            var phoneMsg = f.phone ? validatePhone(f.phone.value) : "";
            var passMsg  = f.password ? validatePassword(f.password.value) : "";
            var confMsg  = f.confirm ? validateConfirm(f.password ? f.password.value : "", f.confirm.value) : "";

            if (f.name)  showError(f.name, nameMsg);
            if (f.email) showError(f.email, emailMsg);
            if (f.phone) showError(f.phone, phoneMsg);
            if (f.password) {
                showError(f.password, passMsg);
                updatePasswordChecklist(f.password.value);
            }
            if (f.confirm) showError(f.confirm, confMsg);

            var isValid = (nameMsg === "" && emailMsg === "" && phoneMsg === "" && passMsg === "" && confMsg === "");

            if (!isValid) {
                if (successEl) {
                    successEl.textContent = "";
                    successEl.style.display = "none";
                }
                var firstInvalid = form.querySelector(".is-invalid");
                if (firstInvalid) {
                    firstInvalid.focus();
                }
            } else {
                // Semua valid! Tampilkan pesan sukses persis gambar contoh
                if (successEl) {
                    successEl.textContent = "Semua data valid";
                    successEl.style.display = "block";
                }
                if (f.name)  f.name.value = normalizeName(f.name.value);
                if (f.phone) f.phone.value = normalizePhone(f.phone.value);
                isSubmitting = true;

                // Beri jeda 2 detik agar status valid dan teks sukses terlihat sebelum form dikirim
                setTimeout(function () {
                    form.submit();
                }, 2000);
            }
        });
    }

    function attachLoginForm(form) {
        if (!form) return;
        var email = form.elements["email"] || document.getElementById("email");
        if (!email) return;

        form.addEventListener("submit", function (event) {
            var msg = validateEmail(email.value);
            showError(email, msg);
            if (msg !== "") {
                event.preventDefault();
                email.focus();
            }
        });

        email.addEventListener("input", function () {
            if (email.classList.contains("is-invalid")) {
                showError(email, validateEmail(email.value));
            }
        });
    }

    return {
        PATTERNS: PATTERNS,
        PASSWORD_RULES: PASSWORD_RULES,
        validateName: validateName,
        validateEmail: validateEmail,
        validatePhone: validatePhone,
        validatePassword: validatePassword,
        validateConfirm: validateConfirm,
        normalizeName: normalizeName,
        normalizePhone: normalizePhone,
        updatePasswordChecklist: updatePasswordChecklist,
        attachRegisterForm: attachRegisterForm,
        attachLoginForm: attachLoginForm
    };
})();

if (typeof module !== "undefined") {
    module.exports = EventifyValidation;
}
