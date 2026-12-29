package com.mazpet.subtrack

import java.time.LocalDate

// Run with WidgetDate.kt on the JVM, without Android framework classes.
fun main() {
    val dates = listOf("2027-01-15", "2026-12-15", "2026-12-31")
    fun next(day: String) = nextWidgetDate(dates.iterator(), LocalDate.parse(day))
    check(next("2026-12-16") == "2026-12-31")
    check(next("2026-12-31") == "2026-12-31")
    check(next("2027-01-01") == "2027-01-15")
    check(next("2027-01-16") == null)
    check(nextWidgetDate(emptyList<String>().iterator(), LocalDate.now()) == null)
    println("Widget date checks passed")
}
