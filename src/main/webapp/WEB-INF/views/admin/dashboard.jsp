
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Admin Dashboard | EventHub</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
          rel="stylesheet">

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        body {
            background: #f4f6f9;
            font-family: Arial, sans-serif;
        }

        .sidebar {
            min-height: 100vh;
            background: #172554;
            color: white;
            padding: 25px 15px;
        }

        .sidebar h3 {
            font-weight: bold;
            margin-bottom: 30px;
        }

        .sidebar a {
            display: block;
            color: #dbeafe;
            text-decoration: none;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 8px;
        }

        .sidebar a:hover {
            background: #1e40af;
            color: white;
        }

        .dashboard-content {
            padding: 30px;
        }

        .stat-card {
            border: none;
            border-radius: 14px;
            padding: 22px;
            height: 100%;
            box-shadow: 0 3px 12px rgba(0,0,0,0.05);
        }

        .stat-card h6 {
            color: #64748b;
        }

        .stat-card h2 {
            font-weight: bold;
            margin-top: 12px;
        }

        .stat-icon {
            font-size: 28px;
        }

        .chart-card {
            background: white;
            border-radius: 14px;
            padding: 22px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.05);
            height: 100%;
        }

        .chart-container {
            position: relative;
            height: 300px;
        }
    </style>
</head>

<body>

<div class="container-fluid">
    <div class="row">

        <!-- Sidebar -->
        <div class="col-lg-2 sidebar">

            <h3>
                <i class="bi bi-calendar-event"></i>
                EventHub
            </h3>

            <a href="${pageContext.request.contextPath}/admin/dashboard">
                <i class="bi bi-speedometer2"></i> Dashboard
            </a>

            <a href="${pageContext.request.contextPath}/admin/users">
                <i class="bi bi-people"></i> Manage Users
            </a>

            <a href="${pageContext.request.contextPath}/admin/events">
                <i class="bi bi-calendar3"></i> Manage Events
            </a>

            <a href="${pageContext.request.contextPath}/admin/pending-events">
                <i class="bi bi-clock-history"></i> Pending Events
            </a>

            <form action="${pageContext.request.contextPath}/logout"
                  method="post" class="mt-4">

                <input type="hidden"
                       name="${_csrf.parameterName}"
                       value="${_csrf.token}">

                <button type="submit" class="btn btn-outline-light w-100">
                    <i class="bi bi-box-arrow-right"></i> Logout
                </button>
            </form>

        </div>

        <!-- Main Content -->
        <div class="col-lg-10 dashboard-content">

            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h2 class="fw-bold">Admin Dashboard</h2>
                    <p class="text-secondary">
                        EventHub platform overview and reports
                    </p>
                </div>

                <span class="badge text-bg-primary p-2">
                    Administrator
                </span>
            </div>

            <!-- Statistics Cards -->
            <div class="row g-4 mb-4">

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Total Users</h6>
                            <i class="bi bi-people stat-icon text-primary"></i>
                        </div>
                        <h2>${totalUsers}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Total Events</h6>
                            <i class="bi bi-calendar-event stat-icon text-info"></i>
                        </div>
                        <h2>${eventStatistics.totalEvents}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Approved Events</h6>
                            <i class="bi bi-check-circle stat-icon text-success"></i>
                        </div>
                        <h2>${eventStatistics.approvedEvents}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Pending Events</h6>
                            <i class="bi bi-hourglass-split stat-icon text-warning"></i>
                        </div>
                        <h2>${eventStatistics.pendingEvents}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Rejected Events</h6>
                            <i class="bi bi-x-circle stat-icon text-danger"></i>
                        </div>
                        <h2>${eventStatistics.rejectedEvents}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Total Registrations</h6>
                            <i class="bi bi-ticket-perforated stat-icon text-primary"></i>
                        </div>
                        <h2>${registrationStatistics.totalRegistrations}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Active Registrations</h6>
                            <i class="bi bi-person-check stat-icon text-success"></i>
                        </div>
                        <h2>${registrationStatistics.activeRegistrations}</h2>
                    </div>
                </div>

                <div class="col-md-6 col-xl-3">
                    <div class="card stat-card">
                        <div class="d-flex justify-content-between">
                            <h6>Cancelled Registrations</h6>
                            <i class="bi bi-person-x stat-icon text-danger"></i>
                        </div>
                        <h2>${registrationStatistics.cancelledRegistrations}</h2>
                    </div>
                </div>

            </div>

            <!-- Charts -->
            <div class="row g-4">

                <div class="col-lg-6">
                    <div class="chart-card">
                        <h5 class="fw-bold mb-4">Event Status Report</h5>

                        <div class="chart-container">
                            <canvas id="eventChart"></canvas>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="chart-card">
                        <h5 class="fw-bold mb-4">Registration Report</h5>

                        <div class="chart-container">
                            <canvas id="registrationChart"></canvas>
                        </div>
                    </div>
                </div>

            </div>

        </div>
    </div>
</div>

<!-- Chart.js -->
<script>
    const eventChart = document.getElementById("eventChart");

    new Chart(eventChart, {
        type: "doughnut",

        data: {
            labels: ["Approved", "Pending", "Rejected"],

            datasets: [{
                data: [
                    Number("${eventStatistics.approvedEvents}"),
                    Number("${eventStatistics.pendingEvents}"),
                    Number("${eventStatistics.rejectedEvents}")
                ],
                backgroundColor: [
                    "#16a34a",
                    "#f59e0b",
                    "#dc2626"
                ],
                borderWidth: 0
            }]
        },

        options: {
            responsive: true,
            maintainAspectRatio: false
        }
    });

    const registrationChart =
        document.getElementById("registrationChart");

    new Chart(registrationChart, {
        type: "pie",

        data: {
            labels: ["Active", "Cancelled"],

            datasets: [{
                data: [
                    Number("${registrationStatistics.activeRegistrations}"),
                    Number("${registrationStatistics.cancelledRegistrations}")
                ],
                backgroundColor: [
                    "#2563eb",
                    "#ef4444"
                ],
                borderWidth: 0
            }]
        },

        options: {
            responsive: true,
            maintainAspectRatio: false
        }
    });
</script>

</body>
</html>
