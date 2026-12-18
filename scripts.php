<?php

$link = mysqli_connect('mariadb', 'cs332g24' , '5ZuAyQF5', 'cs332g24'); // Connection to the database

$query_type = $_POST['query_type'] ?? '';
$page_title = 'Query Results';
$summary_text = '';
$headers = [];
$rows = [];
if ($query_type == "prof_schedule") {
    $ssn = $_POST["ssn"];
    $ssn_digits = preg_replace('/\D/', '', $ssn);

    $query = "SELECT c.Course_NUMBER, c.Course_TITLE, s.Section_NUMBER, s.Section_CLASSROOM, s.Section_DAYS, s.Section_START_TIME, s.Section_END_TIME
              FROM Professors AS p
              JOIN Sections AS s ON s.Section_PROF = p.Prof_SSN
              JOIN Courses AS c ON c.Course_NUMBER = s.Course_NUMBER
              WHERE p.Prof_SSN = '" . $ssn_digits . "'
              ORDER BY c.Course_NUMBER, s.Section_NUMBER";

    $result = $link->query($query);

    while ($row = $result->fetch_assoc()) {
        printf(
            "Course: %s - %s (Sec %s) | Room: %s | Days: %s | Time: %s - %s<br>\n",
            $row["Course_NUMBER"],
            $row["Course_TITLE"],
            $row["Section_NUMBER"],
            $row["Section_CLASSROOM"],
            $row["Section_DAYS"],
            $row["Section_START_TIME"],
            $row["Section_END_TIME"]
        );
    }

} elseif ($query_type == "prof_grades") {
    $course_num = $_POST["course_number"];
    $section_num = $_POST["section_number"];

    $query = "SELECT GRADE, COUNT(*) AS student_count
              FROM Enrollment
              WHERE Course_NUMBER = '" . $course_num . "' AND Section_NUMBER = '" . $section_num . "'
              GROUP BY GRADE
              ORDER BY GRADE";

    $result = $link->query($query);
    while ($row = $result->fetch_assoc()) {
        printf("Grade: %s | Student Count: %s<br>\n", $row["GRADE"], $row["student_count"]);
    }

} elseif ($query_type == "student_section") {
    $course_num = $_POST["course_number"];

    $query = "SELECT s.Section_NUMBER, s.Section_CLASSROOM, s.Section_DAYS, s.Section_START_TIME, s.Section_END_TIME, COUNT(e.CWID) AS enrolled_count
              FROM Sections AS s
              JOIN Enrollment AS e
              ON e.Course_NUMBER = s.Course_NUMBER AND e.Section_NUMBER = s.Section_NUMBER
              WHERE s.Course_NUMBER = '" . $course_num . "'
              GROUP BY s.Section_NUMBER, s.Section_CLASSROOM, s.Section_DAYS, s.Section_START_TIME, s.Section_END_TIME
              ORDER BY s.Section_NUMBER";

    $result = $link->query($query);

    while ($row = $result->fetch_assoc()) {
        printf(
            "Section: %s | Room: %s | Days: %s | Time: %s - %s | Enrolled: %s<br>\n",
            $row["Section_NUMBER"],
            $row["Section_CLASSROOM"],
            $row["Section_DAYS"],
            $row["Section_START_TIME"],
            $row["Section_END_TIME"],
            $row["enrolled_count"]
        );
    }

    $result->free_result();

} elseif ($query_type == "student_transcript") {
    $cwid = $_POST["cwid"];

    $query = "SELECT c.Course_NUMBER, c.Course_TITLE, e.GRADE
              FROM Enrollment AS e
              JOIN Courses AS c ON c.Course_NUMBER = e.Course_NUMBER
              WHERE e.CWID = '" . $cwid . "'
              ORDER BY c.Course_NUMBER";

    $result = $link->query($query);

    while ($row = $result->fetch_assoc()) {
        printf(
            "Course: %s - %s | Grade: %s<br>\n",
            $row["Course_NUMBER"],
            $row["Course_TITLE"],
            $row["GRADE"]
        );
    }

    $result->free_result();
}

$link->close();

?>