<?php

$link = mysqli_connect('mariadb', 'cs332g24' , 'Password', 'DB_Name');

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
    };
        
    $result->free_result();

$link->close();

?>