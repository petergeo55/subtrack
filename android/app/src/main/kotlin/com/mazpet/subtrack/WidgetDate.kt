package com.mazpet.subtrack

import java.time.LocalDate

internal fun nextWidgetDate(dates: Iterator<String>, today: LocalDate): String? =
    // ISO calendar keys sort chronologically. JSON key order is unspecified.
    dates.asSequence().filter { it >= today.toString() }.minOrNull()
