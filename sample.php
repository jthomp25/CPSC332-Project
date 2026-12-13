<?php

$link = mysqli_connect('mariadb', 'cs332g24' , 'Password', 'DB_Name'); // Connection to the database

$query_type = $_POST['query_type'] ?? '';
$page_title = 'Query Results';
$summary_text = '';
$headers = [];
$rows = [];

if ($query_type == "prof_schedule") {
    $ssn = $_POST["ssn"];

    $query = "SELECT c.course_no, c.title, s.section_no, s.classroom, s.meeting_days, s.begin_time, s.end_time
              FROM Professor AS p
              JOIN Section AS s ON s.professor_ssn = p.ssn
              JOIN Course AS c ON c.course_no = s.course_no
              WHERE p.ssn = '" . $ssn . "'
              ORDER BY c.course_no, s.section_no";

    $result = $link->query($query);

    while ($row = $result->fetch_assoc()) {
        printf(
            "Course: %s - %s (Sec %s) | Room: %s | Days: %s | Time: %s - %s<br>\n",
            $row["course_no"],
            $row["title"],
            $row["section_no"],
            $row["classroom"],
            $row["meeting_days"],
            $row["begin_time"],
            $row["end_time"]
        );
    }} elseif ($query_type == "prof_grades") {
        $course_num = $_POST["course_number"];
        $section_num = $_POST["section_number"];

        $query = "SELECT grade, COUNT(*) AS student_count
                  FROM Enrollment
                  WHERE course_no = '" . $course_no . "' AND section_no = '" . $section_no . "'
                  GROUP BY grade
                  ORDER BY grade";

        $result = $link->query($query);
        while($row = $result->fetch_assoc()) {
            printf("Grade: %s | Student Count: %s<br>\n", $row["grade"], $row["student_count"]);
        }

    } elseif ($query_type == "student_section" ) {
        $course_num = $_POST["course_numeber"];

        $query = "SELECT s.section_no, s.classroom, s.meeting_days, s.begin_time, s.end_time, COUNT(e.cwid) AS enrolled_count
              FROM Section AS s
              JOIN Enrollment AS e
              ON e.course_no = s.course_no AND e.section_no = s.section_no
              WHERE s.course_no = '" . $course_no . "'
              GROUP BY s.section_no, s.classroom, s.meeting_days, s.begin_time, s.end_time
              ORDER BY s.section_no";

              $result = $link->query($query);

    while ($row = $result->fetch_assoc()) {
        printf(
            "Section: %s | Room: %s | Days: %s | Time: %s - %s | Enrolled: %s<br>\n",
            $row["section_no"],
            $row["classroom"],
            $row["meeting_days"],
            $row["begin_time"],
            $row["end_time"],
            $row["enrolled_count"]
        );
    }

    $result->free_result();
              
    } elseif ($query_type == "student_transcript") {
    $cwid = $_POST["cwid"];

    $query = "SELECT c.course_no, c.title, e.grade
              FROM Enrollment AS e
              JOIN Course AS c ON c.course_no = e.course_no
              WHERE e.cwid = '" . $cwid . "'
              ORDER BY c.course_no";

    $result = $link->query($query);

    while ($row = $result->fetch_assoc()) {
        printf(
            "Course: %s - %s | Grade: %s<br>\n",
            $row["course_no"],
            $row["title"],
            $row["grade"]
        );
    }

    $result->free_result();
}

$link->close();

?>