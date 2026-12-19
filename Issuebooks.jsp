<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/x-icon" href="logo2.jpg">
    <title>Library Book Issue</title>
    
    <!-- CSS Dependencies -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css"/>
    <!-- Flatpickr Calendar CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <link rel="stylesheet" type="text/css" href="https://npmcdn.com/flatpickr/dist/themes/material_blue.css">

    <style>
        @import url("https://fonts.googleapis.com/css2?family=Ubuntu:wght@300;400;500;700&display=swap");
        
        :root {
            --primary-color: #4e73df;
            --secondary-color: #858796;
            --success-color: #1cc88a;
            --danger-color: #e74a3b;
            --warning-color: #f6c23e;
            --card-bg-light: #ffffff;
            --card-bg-dark: #16213e;
            --text-light: #212529;
            --text-dark: #f8f9fa;
            --body-bg-light: #f8f9fa;
            --body-bg-dark: #1a1a2e;
        }

        [data-bs-theme="dark"] {
            --bs-body-bg: var(--body-bg-dark);
            --bs-body-color: var(--text-dark);
            --card-bg: var(--card-bg-dark);
            --primary-color: #5a67d8;
            --border-color: #495057;
        }

        [data-bs-theme="light"] {
            --bs-body-bg: var(--body-bg-light);
            --bs-body-color: var(--text-light);
            --card-bg: var(--card-bg-light);
            --border-color: #dee2e6;
        }

        body { background-color: var(--bs-body-bg); color: var(--bs-body-color); transition: all 0.3s ease; font-family: 'Ubuntu', sans-serif;}
        .card { background-color: var(--card-bg); border: none; border-radius: 0.75rem; box-shadow: 0 0.25rem 0.75rem rgba(0, 0, 0, 0.1); }
        .issue-details-container { border-left: 4px solid var(--primary-color); padding-left: 1.5rem; }
        .detail-section { margin-bottom: 1.5rem; }
        .detail-section-title { font-size: 1.25rem; font-weight: 600; color: var(--primary-color); margin-bottom: 0.75rem; border-bottom: 1px solid var(--border-color); padding-bottom: 0.5rem; }
        .detail-item { display: flex; margin-bottom: 0.5rem; }
        .detail-label { font-weight: 500; min-width: 120px; color: var(--secondary-color); }
        .detail-value { flex: 1; font-weight: bold; }
        .due-date-picker { max-width: 300px; margin-top: 1.5rem; }
        .theme-toggle-btn { transition: transform 0.3s; }
        .theme-toggle-btn:hover { transform: rotate(15deg); }
        .uppercase-input { text-transform: uppercase; }
        
        .loading-spinner {
            display: inline-block; width: 1rem; height: 1rem; border: 0.2em solid currentColor;
            border-right-color: transparent; border-radius: 50%; animation: spinner-border 0.75s linear infinite; vertical-align: -0.125em;
        }
        @keyframes spinner-border { to { transform: rotate(360deg); } }

        /* Highlighted Alert Styles */
        .fine-highlight-alert {
            background: linear-gradient(135deg, #f6c23e 0%, #f4a20b 100%) !important;
            color: #fff !important;
            border: 2px solid #e08e0b !important;
            box-shadow: 0 4px 15px rgba(246, 194, 62, 0.4) !important;
            font-size: 1.1rem;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.2);
            animation: pulse-border 2s infinite;
        }
        
        .defaulter-block-alert {
            background: linear-gradient(135deg, #e74a3b 0%, #be2617 100%) !important;
            color: #fff !important;
            border: 2px solid #a81c0f !important;
            box-shadow: 0 4px 15px rgba(231, 74, 59, 0.4) !important;
            font-size: 1.2rem;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.2);
        }

        @keyframes pulse-border { 0% { box-shadow: 0 0 0 0 rgba(246, 194, 62, 0.7); } 70% { box-shadow: 0 0 0 10px rgba(246, 194, 62, 0); } 100% { box-shadow: 0 0 0 0 rgba(246, 194, 62, 0); } }
    </style>
</head>
<body>
    <div class="container py-4">
        <div class="row mb-4">
            <div class="col-12">
                <div class="d-flex justify-content-between align-items-center">
                    <button class="btn btn-outline-primary" onclick="window.history.back()">
                        <i class="fas fa-arrow-left me-2"></i>Back
                    </button>
                    <h2 class="text-center mb-0 fw-bold" style="color: var(--primary-color);">
                        <i class="fas fa-book-open me-2"></i>Book Issuance
                    </h2>
                    <button id="themeToggle" class="btn btn-outline-secondary theme-toggle-btn">
                        <i class="fas fa-moon"></i>
                    </button>
                </div>
            </div>
        </div>

        <div class="row justify-content-center">
            <div class="col-lg-8">
                
                <div id="statusAlertContainer" style="display:none;" class="mb-4">
                    <div id="statusAlert" class="alert animate__animated p-4 rounded-3" role="alert"></div>
                </div>

                <div class="card shadow-sm mb-4">
                    <div class="card-body">
                        <form id="issueForm">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label fw-bold">Student CRN</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="fas fa-id-card"></i></span>
                                        <input type="text" class="form-control uppercase-input" id="crn" required autocomplete="off" placeholder="Enter CRN">
                                    </div>
                                    <div class="invalid-feedback" id="crnError" style="display: none;"></div>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-bold">Accession Number</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="fas fa-barcode"></i></span>
                                        <input type="text" class="form-control" id="accessionNo" required placeholder="Enter Book No">
                                    </div>
                                    <div class="invalid-feedback" id="accessionNoError" style="display: none;"></div>
                                </div>
                                <div class="col-12">
                                    <div class="d-flex justify-content-end gap-2">
                                        <button type="button" id="resetBtn" class="btn btn-outline-secondary">
                                            <i class="fas fa-undo me-2"></i>Reset
                                        </button>
                                        <button type="button" id="viewBtn" class="btn btn-primary fw-bold">
                                            <i class="fas fa-eye me-2"></i>View Details
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>

                <div class="card shadow-sm mb-4" id="resultCard" style="display:none;">
                    <div class="card-body">
                        <h4 class="card-title mb-4" style="color: var(--primary-color);">
                            <i class="fas fa-info-circle me-2"></i>Issue Details
                        </h4>
                        
                        <div class="issue-details-container">
                            <div class="detail-section">
                                <div class="detail-section-title">
                                    <i class="fas fa-user-graduate me-2"></i>Student Details
                                </div>
                                <div class="detail-item"><span class="detail-label">Name:</span><span class="detail-value" id="studentName"></span></div>
                                <div class="detail-item"><span class="detail-label">Contact:</span><span class="detail-value" id="studentContact"></span></div>
                                <div class="detail-item"><span class="detail-label">Course:</span><span class="detail-value" id="studentCourse"></span></div>
                            </div>
                            
                            <div class="detail-section">
                                <div class="detail-section-title">
                                    <i class="fas fa-book me-2"></i>Book Details
                                </div>
                                <div class="detail-item"><span class="detail-label">Title:</span><span class="detail-value" id="bookTitle"></span></div>
                                <div class="detail-item"><span class="detail-label">Author:</span><span class="detail-value" id="bookAuthor"></span></div>
                                <div class="detail-item"><span class="detail-label">Edition:</span><span class="detail-value" id="bookEdition"></span></div>
                            </div>
                            
                            <div class="due-date-picker" id="dueDateContainer" style="display:none;">
                                <label class="form-label fw-bold"><i class="fas fa-calendar-day me-2"></i>Select Due Date</label>
                                <!-- Flatpickr input -->
                                <input type="text" class="form-control border-primary bg-white" id="dueDate" required placeholder="Select a valid working day...">
                                <div class="invalid-feedback d-block text-danger mt-1 fw-bold" id="dueDateError" style="display: none;"></div>
                            </div>
                        </div>
                        
                        <div class="d-flex justify-content-end mt-4" id="issueBtnContainer" style="display:none;">
                            <button type="button" id="issueBtn" class="btn btn-success fw-bold px-4 py-2 fs-5">
                                <i class="fas fa-check-circle me-2"></i>Issue Book
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>

    <script>
    $(document).ready(function() {
        
        // --- CALENDAR CONFIGURATION: BLOCK HOLIDAYS & SUNDAYS ---
        const libraryHolidays = [
            '2026-01-26', // Republic Day
            '2026-08-15', // Independence Day
            '2026-10-02', // Gandhi Jayanti
            '2026-10-24', // Dussehra
            '2026-11-12', // Diwali
            '2026-12-25'  // Christmas
        ];

        // Initialize Flatpickr to disable invalid dates
        flatpickr("#dueDate", {
            minDate: new Date().fp_incr(1), // Tomorrow
            disable: [
                function(date) {
                    return (date.getDay() === 0); // Disable Sundays
                },
                ...libraryHolidays // Disable specific dates
            ],
            dateFormat: "Y-m-d",
            onChange: function(selectedDates, dateStr, instance) {
                $('#dueDate').removeClass('is-invalid');
                $('#dueDateError').hide();
            }
        });

        // Theme Init
        function initTheme() {
            const savedTheme = localStorage.getItem('theme') || 'light';
            $('html').attr('data-bs-theme', savedTheme);
            $('#themeToggle i').removeClass('fa-moon fa-sun').addClass(savedTheme === 'dark' ? 'fa-sun' : 'fa-moon');
        }

        $('#themeToggle').click(function() {
            const currentTheme = $('html').attr('data-bs-theme');
            const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
            $('html').attr('data-bs-theme', newTheme);
            localStorage.setItem('theme', newTheme);
            $('#themeToggle i').removeClass('fa-moon fa-sun').addClass(newTheme === 'dark' ? 'fa-sun' : 'fa-moon');
        });
        initTheme();

        $('#crn').on('input', function() { this.value = this.value.toUpperCase(); });

        let typingTimer;
        function runRealTimeChecks() {
            let crn = $('#crn').val().trim();
            let statusContainer = $('#statusAlertContainer');
            let statusAlert = $('#statusAlert');
            
            if(crn !== "") {
                $.post('CheckStudentStatus.jsp', { crn: crn }, function(data) {
                    if(data.status === 'success') {
                        if(data.isDefaulter) {
                            statusAlert.removeClass('fine-highlight-alert').addClass('defaulter-block-alert animate__shakeX');
                            statusAlert.html('<div class="d-flex align-items-center"><i class="fas fa-ban fa-3x me-3"></i><div><strong class="d-block fs-4">TRANSACTION BLOCKED: DEFAULTER STUDENT</strong>This student is not allowed to issue books. Total pending fine is <strong>₹' + data.totalFine + '</strong>.</div></div>');
                            statusContainer.fadeIn();
                            $('#issueBtn').prop('disabled', true);
                        } else if(data.totalFine > 0) {
                            statusAlert.removeClass('defaulter-block-alert animate__shakeX').addClass('fine-highlight-alert animate__headShake');
                            statusAlert.html('<div class="d-flex align-items-center"><i class="fas fa-exclamation-circle fa-3x me-3"></i><div><strong class="d-block fs-4">PENDING FINE NOTICE</strong>This student has a pending fine of <strong>₹' + data.totalFine + '</strong>. You may proceed with the issuance.</div></div>');
                            statusContainer.fadeIn();
                            $('#issueBtn').prop('disabled', false);
                        } else {
                            statusContainer.fadeOut();
                            $('#issueBtn').prop('disabled', false);
                        }
                    }
                }, 'json');
            } else {
                statusContainer.fadeOut();
                $('#issueBtn').prop('disabled', false);
            }
        }

        $('#crn').on('keyup', function() {
            clearTimeout(typingTimer);
            if ($('#crn').val().trim() !== "") {
                typingTimer = setTimeout(runRealTimeChecks, 500);
            }
        });

        $('#crn').on('blur', function() {
            clearTimeout(typingTimer);
            runRealTimeChecks();
        });

        $('#viewBtn').click(function() {
            const crn = $('#crn').val().trim();
            const accessionNo = $('#accessionNo').val().trim();

            $('.is-invalid').removeClass('is-invalid');
            $('.invalid-feedback').hide();

            let isValid = true;
            if (!crn) { $('#crn').addClass('is-invalid'); $('#crnError').text('CRN is required').show(); isValid = false; }
            if (!accessionNo) { $('#accessionNo').addClass('is-invalid'); $('#accessionNoError').text('Accession number is required').show(); isValid = false; }
            if (!isValid) return;

            runRealTimeChecks(); // Ensure banner is up to date

            const $viewBtn = $(this);
            $viewBtn.prop('disabled', true).html('<span class="loading-spinner me-2"></span>Checking...');

            $.post('CheckStudentStatus.jsp', { crn: crn }, function(statusData) {
                if (statusData.status === 'success' && statusData.isDefaulter) {
                    Swal.fire({
                        icon: 'error',
                        title: 'Issuance Blocked!',
                        html: 'This student is a <b>DEFAULTER</b>.<br>Total pending fine: <b>₹' + statusData.totalFine + '</b><br><br><i>No new books can be issued until the fine is cleared.</i>',
                        confirmButtonColor: '#e74a3b'
                    });
                    $viewBtn.prop('disabled', false).html('<i class="fas fa-eye me-2"></i>View Details');
                    $('#resultCard').hide();
                    return; 
                }

                $viewBtn.html('<span class="loading-spinner me-2"></span>Loading Details...');
                $.ajax({
                    url: 'FetchIssueData',
                    type: 'POST',
                    data: { crn: crn, accessionNo: accessionNo },
                    dataType: 'json',
                    success: function(response) {
                        if (response.success) {
                            displayDetails(response);
                            $('#resultCard, #dueDateContainer, #issueBtnContainer').fadeIn();
                        } else {
                            Swal.fire({ icon: 'warning', title: 'Unavailable', text: response.message, confirmButtonColor: '#f6c23e' });
                            $('#resultCard').hide();
                        }
                    },
                    error: function() {
                        Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to fetch details.', confirmButtonColor: '#4e73df' });
                        $('#resultCard').hide();
                    },
                    complete: function() {
                        $viewBtn.prop('disabled', false).html('<i class="fas fa-eye me-2"></i>View Details');
                    }
                });
            }, 'json');
        });

        function displayDetails(data) {
            $('#studentName').text(data.student.name || 'N/A');
            $('#studentContact').text(data.student.contact || 'N/A');
            $('#studentCourse').text(data.student.course || 'N/A');
            $('#bookTitle').text(data.book.book_name || data.book.title || 'N/A');
            $('#bookAuthor').text(data.book.author || 'N/A');
            $('#bookEdition').text(data.book.edition || 'N/A');
            $('#resultCard').data('issueData', {
                crn: $('#crn').val(),
                name: data.student.name,
                contact: data.student.contact,
                course: data.student.course,
                accessionNo: data.book.accessionNo || data.book.accession_number,
                bookTitle: data.book.book_name || data.book.title,
                author: data.book.author,
                edition: data.book.edition
            });
        }

        $('#issueBtn').click(function() {
            const dueDate = $('#dueDate').val();
            if (!dueDate) {
                Swal.fire('Missing Date', 'Please select a valid working day from the calendar.', 'warning');
                $('#dueDate').addClass('is-invalid');
                return;
            }

            const $issueBtn = $(this);
            $issueBtn.prop('disabled', true).html('<span class="loading-spinner me-2"></span>Processing...');

            const issueData = $('#resultCard').data('issueData');
            issueData.dueDate = dueDate;

            $.ajax({
                url: 'IssueBook',
                type: 'POST',
                data: issueData,
                dataType: 'json',
                success: function(response) {
                    if (response.success) {
                        Swal.fire({
                            icon: 'success',
                            title: 'Success!',
                            text: response.message,
                            confirmButtonColor: '#4e73df',
                            timer: 3000
                        }).then(() => { resetForm(); });
                    } else if (response.isDefaulter) {
                        Swal.fire({ icon: 'error', title: 'Issuance Blocked!', text: response.message, confirmButtonColor: '#e74a3b' });
                    } else {
                        Swal.fire({ icon: 'warning', title: 'Notice', text: response.message, confirmButtonColor: '#f6c23e' });
                    }
                },
                error: function() { Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to issue book.', confirmButtonColor: '#4e73df' }); },
                complete: function() { $issueBtn.prop('disabled', false).html('<i class="fas fa-check-circle me-2"></i>Issue Book'); }
            });
        });

        $('#resetBtn').click(function() { resetForm(); });

        function resetForm() {
            $('#issueForm')[0].reset();
            $('#studentName, #studentContact, #studentCourse, #bookTitle, #bookAuthor, #bookEdition').text('');
            $('#resultCard, #dueDateContainer, #issueBtnContainer').hide();
            $('#statusAlertContainer').hide(); 
            $('.is-invalid').removeClass('is-invalid');
            $('.invalid-feedback').hide();
            $('#resultCard').removeData('issueData');
            
            // Clear flatpickr
            document.querySelector("#dueDate")._flatpickr.clear();
            
            $('#issueBtn').prop('disabled', false); 
            $('#crn').focus();
        }
    });
    </script>
</body>
</html>