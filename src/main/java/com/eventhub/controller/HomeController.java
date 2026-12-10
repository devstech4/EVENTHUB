package com.eventhub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import com.eventhub.entity.EventStatus;
import com.eventhub.repository.EventRepository;

@Controller
public class HomeController {

    private final EventRepository eventRepository;

    public HomeController(EventRepository eventRepository) {
        this.eventRepository = eventRepository;
    }

    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute(
                "featuredEvents",
                eventRepository.findTop6ByStatusOrderByEventDateAsc(EventStatus.APPROVED));
        return "home";
    }
}
