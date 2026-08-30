<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/x-icon" href="logo2.jpg">
    <title>Return Books</title>
    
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
            --warning-color: #f6c23e;
            --danger-color: #e74a3b;
            --info-color: #36b9cc;
            --card-bg-light: #ffffff;
            --card-bg-dark: #16213e;
            --text-light: #212529;
            --text-dark: #f8f9fa;
            --body-bg-light: #f8f9fa;
            --body-bg-dark: #1a1a2e;
            --border-color-light: #dee2e6;
            --border-color-dark: #495057;
        }

        [data-bs-theme="dark"] {
            --bs-body-bg: var(--body-bg-dark);
            --bs-body-color: var(--text-dark);
            --card-bg: var(--card-bg-dark);
            --primary-color: #5a67d8;
            --border-color: var(--border-color-dark);
        }

        [data-bs-theme="light"] {
            --bs-body-bg: var(--body-bg-light);
            --bs-body-color: var(--text-light);
            --card-bg: var(--card-bg-light);
            --border-color: var(--border-color-light);
        }

        body { background-color: var(--bs-body-bg); color: var(--bs-body-color); transition: all 0.3s ease; font-family: 'Ubuntu', sans-serif; }
        .card { background-color: var(--card-bg); border: none; border-radius: 0.75rem; box-shadow: 0 0.25rem 0.75rem rgba(0, 0, 0, 0.1); }
        .issue-details-container { border-left: 4px solid var(--primary-color); padding-left: 1.5rem; }
        .detail-section { margin-bottom: 1.5rem; }
        .detail-section-title { font-size: 1.25rem; font-weight: 600; color: var(--primary-color); margin-bottom: 0.75rem; border-bottom: 1px solid var(--border-color); padding-bottom: 0.5rem; }
        .detail-item { display: flex; margin-bottom: 0.5rem; align-items: center; }
        .detail-label { font-weight: 500; min-width: 120px; color: var(--secondary-color); }
        .detail-value { flex: 1; font-weight: bold; }
        .due-date-picker { max-width: 300px; margin-top: 1.5rem; }
        .theme-toggle-btn { transition: transform 0.3s; }
        .theme-toggle-btn:hover { transform: rotate(15deg); }
        .uppercase-input { text-transform: uppercase; }
        
        .status-badge { padding: 5px 10px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; text-transform: uppercase; }
        .status-pending { background-color: var(--info-color); color: white; }
        .status-ondue { background-color: var(--success-color); color: white; }
        .status-overdue { background-color: var(--warning-color); color: #000; }
        .status-defaulter { background-color: var(--danger-color); color: white; }
        .status-returned { background-color: var(--secondary-color); color: white; }
        
        .btn-renew { background-color: var(--warning-color); color: #000; border: none; }
        .btn-renew:hover { background-color: #dda20a; color: #000; }
        .btn-renew:disabled { background-color: #cccccc !important; color: #666 !important; cursor: not-allowed; opacity: 0.7; }
        
        .card-status-pending { border-left: 5px solid var(--info-color); }
        .card-status-ondue { border-left: 5px solid var(--success-color); }
        .card-status-overdue { border-left: 5px solid var(--warning-color); }
        .card-status-defaulter { border-left: 5px solid var(--danger-color); }
        .card-status-returned { border-left: 5px solid var(--secondary-color); }

        /* --- EXTREMELY VISIBLE ALERT STYLES --- */
        .fine-highlight-alert {
            background: linear-gradient(135deg, #f6c23e 0%, #e0a800 100%) !important;
            color: #fff !important;
            border: 3px solid #d39e00 !important;
            box-shadow: 0 5px 20px rgba(246, 194, 62, 0.5) !important;
            font-size: 1.15rem;
            animation: pulse-border 1.5s infinite;
        }
        
        .defaulter-block-alert {
            background: linear-gradient(135deg, #e74a3b 0%, #c0392b 100%) !important;
            color: #fff !important;
            border: 3px solid #a81c0f !important;
            box-shadow: 0 5px 20px rgba(231, 74, 59, 0.5) !important;
            font-size: 1.25rem;
            animation: shake-alert 3s infinite;
        }

        .specific-book-alert {
            background: linear-gradient(135deg, #e74a3b 0%, #c0392b 100%) !important;
            color: #fff !important;
            border: 2px dashed #fff !important;
            font-size: 1.1rem;
            animation: pulse-border-red 1.5s infinite;
        }

        @keyframes pulse-border { 0% { box-shadow: 0 0 0 0 rgba(246, 194, 62, 0.7); } 70% { box-shadow: 0 0 0 15px rgba(246, 194, 62, 0); } 100% { box-shadow: 0 0 0 0 rgba(246, 194, 62, 0); } }
        @keyframes pulse-border-red { 0% { box-shadow: 0 0 0 0 rgba(231, 74, 59, 0.8); } 70% { box-shadow: 0 0 0 15px rgba(231, 74, 59, 0); } 100% { box-shadow: 0 0 0 0 rgba(231, 74, 59, 0); } }
        @keyframes shake-alert { 0%, 100% { transform: translateX(0); } 10%, 30%, 50%, 70%, 90% { transform: translateX(-5px); } 20%, 40%, 60%, 80% { transform: translateX(5px); } }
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
                        <i class="fas fa-book-return me-2"></i>Book Return & Renewal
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
                    <div id="studentStatusAlert" class="alert p-4 rounded-3 mb-2" role="alert" style="display:none;"></div>
                    <div id="bookFineAlert" class="alert specific-book-alert p-3 rounded-3" role="alert" style="display:none;"></div>
                </div>

                <div class="card shadow-sm mb-4">
                    <div class="card-body">
                        <form id="returnForm">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label fw-bold">Student CRN</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="fas fa-id-card"></i></span>
                                        <input type="text" class="form-control uppercase-input" id="crn" required placeholder="Enter CRN">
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
                                    <div class="d-flex justify-content-end gap-2 mt-2">
                                        <button type="button" id="resetBtn" class="btn btn-outline-secondary">
                                            <i class="fas fa-undo me-2"></i>Reset
                                        </button>
                                        <button type="button" id="viewBtn" class="btn btn-primary fw-bold px-4">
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
                            
                            <div class="detail-section">
                                <div class="detail-section-title">
                                    <i class="fas fa-calendar-alt me-2"></i>Issue Details
                                </div>
                                <div class="detail-item"><span class="detail-label">Issue Date:</span><span class="detail-value" id="issueDate"></span></div>
                                <div class="detail-item"><span class="detail-label">Due Date:</span><span class="detail-value" id="dueDate"></span></div>
                                <div class="detail-item"><span class="detail-label">Status:</span><span class="detail-value" id="status"></span></div>
                                
                                <div class="detail-item mt-2" id="fineContainer" style="display:none;">
                                    <span class="detail-label text-danger fw-bold">Fine Amount:</span>
                                    <span class="detail-value text-danger fw-bold fs-5" id="fineAmount"></span>
                                </div>
                                <div class="detail-item" id="daysOverdueContainer" style="display:none;">
                                    <span class="detail-label text-danger">Days Overdue:</span>
                                    <span class="detail-value text-danger" id="daysOverdue"></span>
                                </div>
                            </div>
                            
                            <div class="due-date-picker" id="renewDateContainer" style="display:none;">
                                <label class="form-label fw-bold"><i class="fas fa-calendar-plus me-2"></i>Select New Due Date</label>
                                <!-- Flatpickr Input mapped here -->
                                <input type="text" class="form-control border-primary bg-white" id="renewDate" required placeholder="Select a valid working day...">
                                <div class="invalid-feedback d-block text-danger mt-1 fw-bold" id="renewDateError" style="display: none;"></div>
                            </div>
                        </div>
                        
                        <div class="d-flex justify-content-end gap-2 mt-4" id="actionBtnContainer" style="display:none;">
                            <button type="button" id="renewBtn" class="btn btn-renew fw-bold">
                                <i class="fas fa-sync-alt me-2"></i>Renew Book
                            </button>
                            <button type="button" id="returnBtn" class="btn btn-success fw-bold px-4 py-2">
                                <i class="fas fa-check-circle me-2"></i>Submit Return
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    
    <!-- Flatpickr JS -->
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

        // Initialize Flatpickr for Renewals
        flatpickr("#renewDate", {
            minDate: new Date().fp_incr(1), 
            disable: [
                function(date) { return (date.getDay() === 0); }, // Disable Sundays
                ...libraryHolidays 
            ],
            dateFormat: "Y-m-d",
            onChange: function(selectedDates, dateStr, instance) {
                $('#renewDate').removeClass('is-invalid');
                $('#renewDateError').hide();
            }
        });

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
            let accessionNo = $('#accessionNo').val().trim();
            let statusContainer = $('#statusAlertContainer');
            let studentAlert = $('#studentStatusAlert');
            let bookAlert = $('#bookFineAlert');

            let showStudentAlert = false;
            let showBookAlert = false;

            if (crn !== "") {
                $.post('CheckStudentStatus.jsp', { crn: crn }, function(data) {
                    if (data.status === 'success') {
                        if (data.isDefaulter) {
                            studentAlert.removeClass('fine-highlight-alert').addClass('defaulter-block-alert');
                            studentAlert.html('<div class="d-flex align-items-center"><i class="fas fa-exclamation-triangle fa-3x me-3"></i><div><strong class="d-block fs-4">DEFAULTER STUDENT</strong>This student is a defaulter. Total pending fine is <strong>₹' + data.totalFine + '</strong>. Must collect upon return.</div></div>');
                            showStudentAlert = true;
                        } else if (parseFloat(data.totalFine) > 0) {
                            studentAlert.removeClass('defaulter-block-alert').addClass('fine-highlight-alert');
                            studentAlert.html('<div class="d-flex align-items-center"><i class="fas fa-exclamation-circle fa-3x me-3"></i><div><strong class="d-block fs-4">PENDING FINE NOTICE</strong>This student owes a total fine of <strong>₹' + data.totalFine + '</strong>.</div></div>');
                            showStudentAlert = true;
                        }

                        if (accessionNo !== "") {
                            $.post('FetchReturnData', { crn: crn, accessionNo: accessionNo }, function(bookData) {
                                if (bookData.success && bookData.data && bookData.data.status !== 'RETURNED' && parseFloat(bookData.data.fine_amount) > 0) {
                                    bookAlert.html('<div class="d-flex align-items-center justify-content-center"><i class="fas fa-radiation fa-2x me-3"></i><div><strong>WARNING:</strong> This specific book has accrued a fine of <strong>₹' + bookData.data.fine_amount + '</strong> (' + bookData.data.days_overdue + ' days late).</div></div>');
                                    showBookAlert = true;
                                }
                                renderAlerts(showStudentAlert, showBookAlert);
                            }, 'json').fail(function() { renderAlerts(showStudentAlert, showBookAlert); });
                        } else {
                            renderAlerts(showStudentAlert, showBookAlert);
                        }
                    } else { renderAlerts(false, false); }
                }, 'json').fail(function() { renderAlerts(false, false); });
            } else { renderAlerts(false, false); }

            function renderAlerts(student, book) {
                if (student) studentAlert.show(); else studentAlert.hide();
                if (book) bookAlert.show(); else bookAlert.hide();
                if (student || book) { statusContainer.fadeIn(); } else { statusContainer.fadeOut(); }
            }
        }

        $('#crn, #accessionNo').on('input', function() {
            clearTimeout(typingTimer);
            if ($('#crn').val().trim() !== "") { typingTimer = setTimeout(runRealTimeChecks, 500); } 
            else { $('#statusAlertContainer').fadeOut(); }
        });

        $('#crn, #accessionNo').on('blur', function() {
            clearTimeout(typingTimer);
            if ($('#crn').val().trim() !== "") { runRealTimeChecks(); }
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

            runRealTimeChecks();
            const $viewBtn = $(this);
            $viewBtn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Loading...');

            $.post('CheckStudentStatus.jsp', { crn: crn }, function(statusData) {
                let globalFine = 0;
                let isGlobalDefaulter = false;
                
                if(statusData.status === 'success') {
                    globalFine = parseFloat(statusData.totalFine);
                    isGlobalDefaulter = statusData.isDefaulter;
                }

                $.ajax({
                    url: 'FetchReturnData',
                    type: 'POST',
                    data: { crn: crn, accessionNo: accessionNo },
                    dataType: 'json',
                    success: function(response) {
                        
                        if (!response.success || !response.data || response.data.status.toUpperCase() === 'RETURNED') {
                            Swal.fire({ icon: 'error', title: 'Data Not Found', text: 'No active issue record found. This book may have already been returned.', confirmButtonColor: '#e74a3b' });
                            $('#resultCard').hide();
                            return;
                        }

                        displayDetails(response);
                        $('#resultCard, #actionBtnContainer').fadeIn();
                        setCardStatus(response.data.status);
                        
                        let bookFine = parseFloat(response.data.fine_amount) || 0;
                        
                        // DISABLE RENEW IF ANY FINE EXISTS
                        if (isGlobalDefaulter || response.data.status === 'DEFAULTER' || globalFine > 0 || bookFine > 0) {
                            $('#renewBtn').prop('disabled', true);
                            $('#renewBtn').attr('title', 'Renewal blocked: Outstanding fine must be cleared first.');
                            $('#returnBtn').prop('disabled', false); 
                            $('#renewDateContainer').hide();
                        } else {
                            $('#renewBtn, #returnBtn').prop('disabled', false);
                            $('#renewBtn').removeAttr('title');
                            $('#renewDateContainer').hide();
                        }
                    },
                    error: function() {
                        Swal.fire({ icon: 'error', title: 'Data Not Found', text: 'Failed to fetch details.', confirmButtonColor: '#e74a3b' });
                        $('#resultCard').hide();
                    },
                    complete: function() {
                        $viewBtn.prop('disabled', false).html('<i class="fas fa-eye me-2"></i>View Details');
                    }
                });
            }, 'json');
        });

        function setCardStatus(status) {
            $('#resultCard').removeClass('card-status-pending card-status-ondue card-status-overdue card-status-defaulter card-status-returned');
            let normalizedStatus = status.toUpperCase();
            switch(normalizedStatus) {
                case 'ON DUE':
                case 'ISSUED': $('#resultCard').addClass('card-status-ondue'); break;
                case 'OVERDUE': $('#resultCard').addClass('card-status-overdue'); break;
                case 'DEFAULTER': $('#resultCard').addClass('card-status-defaulter'); break;
                default: $('#resultCard').addClass('card-status-pending');
            }
        }

        function displayDetails(response) {
            let data = response.data;
            $('#studentName').text(data.student_name || 'N/A');
            $('#studentContact').text(data.contact || 'N/A');
            $('#studentCourse').text(data.course || 'N/A');
            $('#bookTitle').text(data.book_title || 'N/A');
            $('#bookAuthor').text(data.author || 'N/A');
            $('#bookEdition').text(data.edition || 'N/A');
            $('#issueDate').text(formatDate(data.issue_date) || 'N/A');
            $('#dueDate').text(formatDate(data.due_date) || 'N/A');
            
            let status = data.status ? data.status.toUpperCase() : 'ISSUED';
            let statusClass = 'status-pending';
            switch(status) {
                case 'ON DUE':
                case 'ISSUED': statusClass = 'status-ondue'; break;
                case 'OVERDUE': statusClass = 'status-overdue'; break;
                case 'DEFAULTER': statusClass = 'status-defaulter'; break;
                default: statusClass = 'status-pending';
            }
            $('#status').html(`<span class="status-badge ${statusClass}">${status}</span>`);
            
            $('#resultCard').data('issueData', {
                issueId: data.issue_id, crn: data.crn, accessionNo: data.accession_number,
                currentDueDate: data.due_date, fineAmount: data.fine_amount || 0,
                daysOverdue: data.days_overdue || 0, status: status
            });
        }
        
        function formatDate(dateString) {
            if (!dateString) return 'N/A';
            const date = new Date(dateString);
            return date.toLocaleDateString('en-IN');
        }

        $('#renewBtn').click(function() {
            const issueData = $('#resultCard').data('issueData');
            if ($('#renewDateContainer').is(':hidden')) {
                $('#renewDateContainer').fadeIn();
                return;
            }
            
            const renewDate = $('#renewDate').val();
            if (!renewDate) {
                Swal.fire('Missing Date', 'Please select a valid working day from the calendar.', 'warning');
                return;
            }

            const $renewBtn = $(this);
            $renewBtn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Processing...');
            issueData.newDueDate = renewDate;

            $.ajax({
                url: 'RenewBook',
                type: 'POST',
                data: issueData,
                dataType: 'json',
                success: function(response) {
                    if (response.success) {
                        Swal.fire({ icon: 'success', title: 'Success!', text: response.message, confirmButtonColor: '#4e73df' }).then(() => {
                            $('#status').html('<span class="status-badge status-ondue">ISSUED</span>');
                            $('#dueDate').text(response.data.new_due_date);
                            $('#renewDateContainer').hide();
                            issueData.status = 'ISSUED';
                            issueData.due_date = response.data.new_due_date;
                            $('#resultCard').data('issueData', issueData);
                            setCardStatus('ISSUED');
                            runRealTimeChecks(); 
                        });
                    } else { Swal.fire({ icon: 'error', title: 'Error', text: response.message, confirmButtonColor: '#e74a3b' }); }
                },
                error: function() { Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to renew book.', confirmButtonColor: '#e74a3b' }); },
                complete: function() { $renewBtn.prop('disabled', false).html('<i class="fas fa-sync-alt me-2"></i>Renew Book'); }
            });
        });

        $('#returnBtn').click(function() {
            Swal.fire({
                title: 'Confirm Return',
                text: 'Are you sure you want to mark this book as returned?',
                icon: 'question',
                showCancelButton: true,
                confirmButtonColor: '#1cc88a',
                cancelButtonColor: '#d33',
                confirmButtonText: 'Yes, return it!'
            }).then((result) => {
                if (result.isConfirmed) {
                    const $returnBtn = $(this);
                    $returnBtn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Processing...');
                    const issueData = $('#resultCard').data('issueData');

                    $.ajax({
                        url: 'ReturnBook',
                        type: 'POST',
                        data: issueData,
                        dataType: 'json',
                        success: function(response) {
                            if (response.success) {
                                Swal.fire({ icon: 'success', title: 'Returned Successfully!', text: response.message, confirmButtonColor: '#1cc88a' }).then(() => { resetForm(); });
                            } else { Swal.fire({ icon: 'error', title: 'Error', text: response.message, confirmButtonColor: '#e74a3b' }); }
                        },
                        error: function() { Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to return book.', confirmButtonColor: '#e74a3b' }); },
                        complete: function() { $returnBtn.prop('disabled', false).html('<i class="fas fa-check-circle me-2"></i>Submit Return'); }
                    });
                }
            });
        });

        $('#resetBtn').click(function() { resetForm(); });

        function resetForm() {
            $('#returnForm')[0].reset();
            $('#studentName, #studentContact, #studentCourse, #bookTitle, #bookAuthor, #bookEdition, #issueDate, #dueDate, #status').text('');
            $('#resultCard, #renewDateContainer, #actionBtnContainer').hide();
            $('#statusAlertContainer').fadeOut();
            $('#studentStatusAlert, #bookFineAlert').hide();
            $('.is-invalid').removeClass('is-invalid');
            $('.invalid-feedback').hide();
            $('#resultCard').removeData('issueData');
            
            // Clear flatpickr
            if(document.querySelector("#renewDate")._flatpickr) {
                document.querySelector("#renewDate")._flatpickr.clear();
            }
            
            $('#renewBtn').prop('disabled', false).removeAttr('title');
            $('#crn').focus();
        }
    });
    </script>
</body>
</html>