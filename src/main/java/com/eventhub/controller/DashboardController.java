
package com.eventhub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class DashboardController {

    @GetMapping("/dashboard/index")
    public String showDashboard() {
        return "dashboard/index";
    }

    @GetMapping("/attendee/dashboard")
    public String showAttendeeDashboard() {
        return "attendee/dashboard";
    }
}
