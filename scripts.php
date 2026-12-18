<?php
// Tell the site that the response is JSON text and not plaintext
header('Content-Type: application/json; charset=utf-8');

$link = mysqli_connect('mariadb', 'cs332g24' , '5ZuAyQF5', 'cs332g24');
$query_type = $_POST['query_type'] ?? '';
$rows = [];

if ($query_type === 'prof_schedule') {
    $ssn_digits = $link->real_escape_string(preg_replace('/\D/', '', $_POST['ssn'] ?? ''));
    $query = "SELECT c.Course_NUMBER, c.Course_TITLE, s.Section_NUMBER, s.Section_CLASSROOM, s.Section_DAYS, s.Section_START_TIME, s.Section_END_TIME
              FROM Professors AS p
              JOIN Sections AS s ON s.Section_PROF = p.Prof_SSN
              JOIN Courses AS c ON c.Course_NUMBER = s.Course_NUMBER
              WHERE p.Prof_SSN = '$ssn_digits'
              ORDER BY c.Course_NUMBER, s.Section_NUMBER";
    $result = $link->query($query);
    while ($result && $row = $result->fetch_assoc()) {
        // These are the new formats displaying the information from the SQL which the hmtl will use to display the information in the table
        $rows[] = [
            'course_title' => $row['Course_NUMBER'] . ' - ' . $row['Course_TITLE'] . ' (Sec ' . $row['Section_NUMBER'] . ')',
            'classroom'    => $row['Section_CLASSROOM'],
            'days'         => $row['Section_DAYS'],
            'time'         => $row['Section_START_TIME'] . ' - ' . $row['Section_END_TIME'],
        ];
    }
} elseif ($query_type === 'prof_grades') {
    $course_num  = $link->real_escape_string($_POST['course_number'] ?? '');
    $section_num = $link->real_escape_string($_POST['section_number'] ?? '');
    $query = "SELECT GRADE, COUNT(*) AS student_count
              FROM Enrollment
              WHERE Course_NUMBER = '$course_num' AND Section_NUMBER = '$section_num'
              GROUP BY GRADE ORDER BY GRADE";
    $result = $link->query($query);
    while ($result && $row = $result->fetch_assoc()) {
        $rows[] = [
            'grade'         => $row['GRADE'],
            'student_count' => (int) $row['student_count'],
        ];
    }
} elseif ($query_type === 'student_section') {
    $course_num = $link->real_escape_string($_POST['course_number'] ?? '');
    $query = "SELECT s.Section_NUMBER, s.Section_CLASSROOM, s.Section_DAYS, s.Section_START_TIME, s.Section_END_TIME, COUNT(e.CWID) AS enrolled_count
              FROM Sections AS s
              JOIN Enrollment AS e
              ON e.Course_NUMBER = s.Course_NUMBER AND e.Section_NUMBER = s.Section_NUMBER
              WHERE s.Course_NUMBER = '$course_num'
              GROUP BY s.Section_NUMBER, s.Section_CLASSROOM, s.Section_DAYS, s.Section_START_TIME, s.Section_END_TIME
              ORDER BY s.Section_NUMBER";
    $result = $link->query($query);
    while ($result && $row = $result->fetch_assoc()) {
        $rows[] = [
            'section_number' => $row['Section_NUMBER'],
            'classroom'      => $row['Section_CLASSROOM'],
            'days'           => $row['Section_DAYS'],
            'time'           => $row['Section_START_TIME'] . ' - ' . $row['Section_END_TIME'],
            'enrolled'       => (int) $row['enrolled_count'],
        ];
    }
} elseif ($query_type === 'student_transcript') {
    $cwid = $link->real_escape_string($_POST['cwid'] ?? '');
    $query = "SELECT c.Course_NUMBER, c.Course_TITLE, e.GRADE
              FROM Enrollment AS e
              JOIN Courses AS c ON c.Course_NUMBER = e.Course_NUMBER
              WHERE e.CWID = '$cwid'
              ORDER BY c.Course_NUMBER";
    $result = $link->query($query);
    while ($result && $row = $result->fetch_assoc()) {
        $rows[] = [
            'course_taken' => $row['Course_NUMBER'] . ' - ' . $row['Course_TITLE'],
            'grade'        => $row['GRADE'],
        ];
    }
}

echo json_encode(['rows' => $rows]);
$link->close();
