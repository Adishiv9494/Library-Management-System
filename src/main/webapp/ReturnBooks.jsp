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
        
        .btn-renew { background-color: var(--warning-color); color: #000; border: none; }
        .btn-renew:hover { background-color: #dda20a; color: #000; }
        
        .card-status-pending { border-left: 5px solid var(--info-color); }
        .card-status-ondue { border-left: 5px solid var(--success-color); }
        .card-status-overdue { border-left: 5px solid var(--warning-color); }
        .card-status-defaulter { border-left: 5px solid var(--danger-color); }

        /* Fine Highlights */
        .fine-box { background-color: rgba(231, 74, 59, 0.1); border-left: 4px solid var(--danger-color); padding: 10px 15px; border-radius: 8px; margin-top: 10px; }
        .fine-amount { color: var(--danger-color); font-weight: bold; font-size: 1.25rem; }

        /* Dynamic Alert Box Styles (Matches IssueBooks) */
        .fine-highlight-alert {
            background: linear-gradient(135deg, #f6c23e 0%, #f4a20b 100%);
            color: #fff;
            border: 2px solid #e08e0b;
            box-shadow: 0 4px 15px rgba(246, 194, 62, 0.4);
            font-size: 1.1rem;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.2);
            animation: pulse-border 2s infinite;
        }
        
        .defaulter-block-alert {
            background: linear-gradient(135deg, #e74a3b 0%, #be2617 100%);
            color: #fff;
            border: 2px solid #a81c0f;
            box-shadow: 0 4px 15px rgba(231, 74, 59, 0.4);
            font-size: 1.2rem;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.2);
        }

        @keyframes pulse-border {
            0% { box-shadow: 0 0 0 0 rgba(246, 194, 62, 0.7); }
            70% { box-shadow: 0 0 0 10px rgba(246, 194, 62, 0); }
            100% { box-shadow: 0 0 0 0 rgba(246, 194, 62, 0); }
        }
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
                
                <!-- DYNAMIC FINE / DEFAULTER WARNING SECTION (Matches IssueBooks) -->
                <div id="statusAlertContainer" style="display:none;" class="mb-4">
                    <div id="statusAlert" class="alert animate__animated p-4 rounded-3" role="alert"></div>
                </div>

                <!-- Input Form Card -->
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

                <!-- Results Card -->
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
                                <div class="detail-item mb-3"><span class="detail-label">Status:</span><span class="detail-value" id="status"></span></div>
                                
                                <!-- HIGHLY VISIBLE FINE HIGHLIGHT BOX FOR THIS SPECIFIC BOOK -->
                                <div class="fine-box animate__animated animate__fadeIn" id="fineContainer" style="display:none;">
                                    <div class="detail-item m-0">
                                        <span class="detail-label text-danger fw-bold"><i class="fas fa-exclamation-circle me-1"></i> Pending Fine:</span>
                                        <span class="detail-value fine-amount" id="fineAmount"></span>
                                    </div>
                                    <div class="detail-item m-0 mt-1 text-danger">
                                        <span class="detail-label text-danger">Days Overdue:</span>
                                        <span class="detail-value" id="daysOverdue"></span>
                                    </div>
                                    <small class="text-muted d-block mt-2"><i class="fas fa-info-circle"></i> Fine must be collected upon return.</small>
                                </div>
                            </div>
                            
                            <div class="due-date-picker" id="renewDateContainer" style="display:none;">
                                <label class="form-label fw-bold"><i class="fas fa-calendar-plus me-2"></i>Select New Due Date</label>
                                <input type="date" class="form-control border-primary" id="renewDate" required>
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
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

    <script>
    $(document).ready(function() {
        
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

        $('#crn').on('input', function() {
            this.value = this.value.toUpperCase();
        });

        // 1. DYNAMIC STUDENT STATUS CHECKER (Triggers global banner if student has fines)
        function checkStudentFine(crn) {
            let statusContainer = $('#statusAlertContainer');
            let statusAlert = $('#statusAlert');
            
            if(crn !== "") {
                $.post('CheckStudentStatus.jsp', { crn: crn }, function(data) {
                    if(data.status === 'success') {
                        if(data.isDefaulter) {
                            statusAlert.removeClass('fine-highlight-alert').addClass('defaulter-block-alert animate__shakeX');
                            statusAlert.html('<div class="d-flex align-items-center"><i class="fas fa-exclamation-triangle fa-3x me-3"></i><div><strong class="d-block fs-4">DEFAULTER STUDENT</strong>This student is a defaulter. Total pending fine is <strong>₹' + data.totalFine + '</strong>. Please ensure the fine is collected upon return.</div></div>');
                            statusContainer.fadeIn();
                        } else if(data.totalFine > 0) {
                            statusAlert.removeClass('defaulter-block-alert animate__shakeX').addClass('fine-highlight-alert animate__headShake');
                            statusAlert.html('<div class="d-flex align-items-center"><i class="fas fa-exclamation-circle fa-3x me-3"></i><div><strong class="d-block fs-4">PENDING FINE NOTICE</strong>This student has a total pending fine of <strong>₹' + data.totalFine + '</strong>.</div></div>');
                            statusContainer.fadeIn();
                        } else {
                            statusContainer.fadeOut();
                        }
                    }
                }, 'json');
            } else {
                statusContainer.fadeOut();
            }
        }

        $('#crn').on('blur', function() {
            checkStudentFine($(this).val().trim());
        });

        // 2. VIEW DETAILS LOGIC 
        $('#viewBtn').click(function() {
            const crn = $('#crn').val().trim();
            const accessionNo = $('#accessionNo').val().trim();

            $('.is-invalid').removeClass('is-invalid');
            $('.invalid-feedback').hide();

            let isValid = true;
            if (!crn) { $('#crn').addClass('is-invalid'); $('#crnError').text('CRN is required').show(); isValid = false; }
            if (!accessionNo) { $('#accessionNo').addClass('is-invalid'); $('#accessionNoError').text('Accession number is required').show(); isValid = false; }
            if (!isValid) return;

            checkStudentFine(crn);

            const $viewBtn = $(this);
            $viewBtn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Loading...');

            $.ajax({
                url: 'FetchReturnData',
                type: 'POST',
                data: { crn: crn, accessionNo: accessionNo },
                dataType: 'json',
                success: function(response) {
                    
                    // CRITICAL FIX: If no active record exists (or it's already returned), show "Data Not Found"
                    if (!response.success || !response.data) {
                        Swal.fire({
                            icon: 'error',
                            title: 'Data Not Found',
                            text: 'No active issue record found. This book may have already been returned.',
                            confirmButtonColor: '#e74a3b'
                        });
                        $('#resultCard').hide();
                        return;
                    }

                    // Otherwise, show active record
                    displayDetails(response);
                    $('#resultCard, #actionBtnContainer').fadeIn();
                    setCardStatus(response.data.status);
                    
                    if (response.data.status === 'DEFAULTER') {
                        $('#renewBtn').prop('disabled', true); 
                        $('#returnBtn').prop('disabled', false); 
                        $('#renewDateContainer').hide();
                    } else if (response.data.status === 'OVERDUE') {
                        if (response.data.days_overdue > 14) { $('#renewBtn').prop('disabled', true); } 
                        else { $('#renewBtn').prop('disabled', false); }
                        $('#returnBtn').prop('disabled', false);
                        $('#renewDateContainer').hide();
                    } else {
                        $('#renewBtn, #returnBtn').prop('disabled', false);
                        const tomorrow = new Date();
                        tomorrow.setDate(tomorrow.getDate() + 1);
                        $('#renewDate').attr('min', tomorrow.toISOString().split('T')[0]);
                    }
                },
                error: function(xhr, status, error) {
                    Swal.fire({
                        icon: 'error',
                        title: 'Data Not Found',
                        text: 'Failed to fetch details or data is not found.',
                        confirmButtonColor: '#e74a3b'
                    });
                    $('#resultCard').hide();
                },
                complete: function() {
                    $viewBtn.prop('disabled', false).html('<i class="fas fa-eye me-2"></i>View Details');
                }
            });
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

        function displayDetails(data) {
            $('#studentName').text(data.data.student_name || 'N/A');
            $('#studentContact').text(data.data.contact || 'N/A');
            $('#studentCourse').text(data.data.course || 'N/A');
            $('#bookTitle').text(data.data.book_title || 'N/A');
            $('#bookAuthor').text(data.data.author || 'N/A');
            $('#bookEdition').text(data.data.edition || 'N/A');
            $('#issueDate').text(formatDate(data.data.issue_date) || 'N/A');
            $('#dueDate').text(formatDate(data.data.due_date) || 'N/A');
            
            let status = data.data.status ? data.data.status.toUpperCase() : 'ISSUED';
            let statusClass = 'status-pending';
            
            switch(status) {
                case 'ON DUE':
                case 'ISSUED': statusClass = 'status-ondue'; break;
                case 'OVERDUE': statusClass = 'status-overdue'; break;
                case 'DEFAULTER': statusClass = 'status-defaulter'; break;
                default: statusClass = 'status-pending';
            }
            
            $('#status').html(`<span class="status-badge ${statusClass}">${status}</span>`);
            
            // Highlight specific book's fine inside the card
            if (data.data.fine_amount && data.data.fine_amount > 0) {
                $('#fineAmount').text('₹' + parseFloat(data.data.fine_amount).toFixed(2));
                $('#daysOverdue').text(data.data.days_overdue + ' days');
                $('#fineContainer').show();
            } else {
                $('#fineContainer').hide();
            }
            
            $('#resultCard').data('issueData', {
                issueId: data.data.issue_id,
                crn: data.data.crn,
                accessionNo: data.data.accession_number,
                currentDueDate: data.data.due_date,
                fineAmount: data.data.fine_amount || 0,
                daysOverdue: data.data.days_overdue || 0,
                status: status
            });
        }
        
        function formatDate(dateString) {
            if (!dateString) return 'N/A';
            const date = new Date(dateString);
            return date.toLocaleDateString('en-IN');
        }

        // 3. RENEW LOGIC
        $('#renewBtn').click(function() {
            const issueData = $('#resultCard').data('issueData');
            if ($('#renewDateContainer').is(':hidden')) {
                $('#renewDateContainer').fadeIn();
                return;
            }
            
            const renewDate = $('#renewDate').val();
            $('#renewDate').removeClass('is-invalid');
            $('.invalid-feedback').remove();

            let isValid = true;
            if (!renewDate) {
                $('#renewDate').addClass('is-invalid');
                $('#renewDate').after('<div class="invalid-feedback d-block">Please select a new due date</div>');
                isValid = false;
            } else {
                const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
                if (!dateRegex.test(renewDate)) {
                    $('#renewDate').addClass('is-invalid');
                    $('#renewDate').after('<div class="invalid-feedback d-block">Please use YYYY-MM-DD format</div>');
                    isValid = false;
                } else {
                    const selectedDate = new Date(renewDate);
                    const today = new Date();
                    today.setHours(0, 0, 0, 0);
                    if (selectedDate <= today) {
                        $('#renewDate').addClass('is-invalid');
                        $('#renewDate').after('<div class="invalid-feedback d-block">New due date must be after today</div>');
                        isValid = false;
                    }
                }
            }

            if (!isValid) return;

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
                        Swal.fire({
                            icon: 'success',
                            title: 'Success!',
                            text: response.message,
                            confirmButtonColor: '#4e73df'
                        }).then(() => {
                            $('#status').html('<span class="status-badge status-ondue">ISSUED</span>');
                            $('#dueDate').text(response.data.new_due_date);
                            $('#renewDateContainer').hide();
                            issueData.status = 'ISSUED';
                            issueData.due_date = response.data.new_due_date;
                            $('#resultCard').data('issueData', issueData);
                            setCardStatus('ISSUED');
                            $('#fineContainer').hide();
                            
                            // Re-check global fine banner
                            checkStudentFine(issueData.crn);
                        });
                    } else {
                        Swal.fire({ icon: 'error', title: 'Error', text: response.message, confirmButtonColor: '#e74a3b' });
                    }
                },
                error: function() {
                    Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to renew book.', confirmButtonColor: '#e74a3b' });
                },
                complete: function() {
                    $renewBtn.prop('disabled', false).html('<i class="fas fa-sync-alt me-2"></i>Renew Book');
                }
            });
        });

        // 4. RETURN LOGIC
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
                                Swal.fire({
                                    icon: 'success',
                                    title: 'Returned Successfully!',
                                    text: response.message,
                                    confirmButtonColor: '#1cc88a'
                                }).then(() => {
                                    resetForm();
                                });
                            } else {
                                Swal.fire({
                                    icon: 'error',
                                    title: 'Error',
                                    text: response.message,
                                    confirmButtonColor: '#e74a3b'
                                });
                            }
                        },
                        error: function() {
                            Swal.fire({
                                icon: 'error',
                                title: 'Error',
                                text: 'Failed to return book. Please check your connection.',
                                confirmButtonColor: '#e74a3b'
                            });
                        },
                        complete: function() {
                            $returnBtn.prop('disabled', false).html('<i class="fas fa-check-circle me-2"></i>Submit Return');
                        }
                    });
                }
            });
        });

        $('#resetBtn').click(function() { resetForm(); });

        function resetForm() {
            $('#returnForm')[0].reset();
            $('#studentName, #studentContact, #studentCourse, #bookTitle, #bookAuthor, #bookEdition, #issueDate, #dueDate, #status, #fineAmount, #daysOverdue').text('');
            $('#resultCard, #renewDateContainer, #actionBtnContainer, #fineContainer').hide();
            $('#statusAlertContainer').hide();
            $('.is-invalid').removeClass('is-invalid');
            $('.invalid-feedback').hide();
            $('#resultCard').removeData('issueData');
            $('#renewDate').val('');
            $('#crn').focus();
            $('#resultCard').removeClass('card-status-pending card-status-ondue card-status-overdue card-status-defaulter card-status-returned');
        }

        $('#crn, #accessionNo').on('blur', function() {
            const $input = $(this);
            if (!$input.val().trim()) {
                $input.addClass('is-invalid');
                if (!$input.next('.invalid-feedback').length) {
                    $input.after('<div class="invalid-feedback d-block">This field is required</div>');
                }
            } else {
                $input.removeClass('is-invalid');
                $input.next('.invalid-feedback').remove();
            }
        });
    });
    </script>
</body>
</html>