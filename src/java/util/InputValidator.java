package util;

import java.util.regex.Pattern;

/**
 * Validasi masukan sisi server dengan Regular Expression.
 * Polanya sengaja sama dengan web/js/validation.js.
 */
public final class InputValidator {

    private InputValidator() { }

    private static final Pattern NAME = Pattern.compile(
        "^(?=.{3,100}$)[A-Za-z]+(?:[ .'-]+[A-Za-z]+)*\\.?$");

    private static final Pattern EMAIL = Pattern.compile(
        "^(?=.{6,100}$)[A-Za-z0-9]+(?:[._%+-][A-Za-z0-9]+)*@"
      + "[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?"
      + "(?:\\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)*\\.[A-Za-z]{2,}$");

    private static final Pattern PHONE = Pattern.compile(
        "^(?:\\+62|62|0)[0-9]{9,13}$");

    private static final Pattern PASSWORD = Pattern.compile(
        "^(?=.*[A-Z]).{6,64}$");

    /** Rapikan spasi ganda dan spasi di tepi: "  budi   santoso " -> "budi santoso" */
    public static String normalizeName(String s) {
        return s == null ? "" : s.replaceAll("\\s+", " ").trim();
    }

    public static String normalizePhone(String s) {
        return s == null ? "" : s.replaceAll("[\\s-]+", "").trim();
    }

    public static boolean isValidName(String s)     { return s != null && NAME.matcher(normalizeName(s)).matches(); }
    public static boolean isValidEmail(String s)    { return s != null && EMAIL.matcher(s.trim()).matches(); }
    public static boolean isValidPhone(String s)    { return s != null && PHONE.matcher(normalizePhone(s)).matches(); }
    public static boolean isValidPassword(String s) { return s != null && PASSWORD.matcher(s).matches(); }
}
