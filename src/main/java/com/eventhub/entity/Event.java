
package com.eventhub.entity;

import java.time.LocalDateTime;

import jakarta.persistence.*;

import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;

@Entity
@Table(name = "events")
public class Event {
	

@Column(unique = true, length = 200)
private String slug;


public String getSlug() {
    return slug;
}

public void setSlug(String slug) {
    this.slug = slug;
}
	

	@Enumerated(EnumType.STRING)
	@Column(nullable = false)
	private EventStatus status = EventStatus.PENDING;
	
	public EventStatus getStatus() {
	    return status;
	}

	public void setStatus(EventStatus status) {
	    this.status = status;
	}

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    @Column(nullable = false, length = 3000)
    private String description;

    @Column(nullable = false)
    private String category;

    @Column(nullable = false)
    private String location;

    @Column(nullable = false)
    private LocalDateTime eventDate;

    @Column(nullable = false)
    private Integer capacity;

    private LocalDateTime createdAt;

    
    @Column(length = 20)
    private String startTime;

    @Column(length = 20)
    private String endTime;

    @Column(length = 20)
    private String eventMode = "OFFLINE";

    @Column(length = 150)
    private String contactEmail;

    @Column(length = 30)
    private String contactPhone;

    
    private LocalDateTime registrationStartDate;

    private LocalDateTime registrationEndDate;

    private boolean registrationsClosed = false;

    

    @Column(length = 500)
    private String bannerImageUrl;

    @Column(length = 500)
    private String eventLogoUrl;

    @Column(length = 30)
    private String landingTemplate = "CLASSIC";

    @Column(length = 20)
    private String primaryColor = "#2563eb";

    @Column(length = 20)
    private String accentColor = "#0f172a";

    @Column(length = 80)
    private String fontFamily = "Inter, Arial, sans-serif";

    @Column(length = 200)
    private String heroHeading;

    @Column(length = 1000)
    private String highlights;

    @Column(length = 1000)
    private String rejectionReason;

    @Column(length = 1000)
    private String shortDescription;

    @Column(length = 1000)
    private String organizerInformation;

    private boolean landingPagePublished = false;


    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "organizer_id", nullable = false)
    private User organizer;

    @PrePersist
    public void onCreate() {
        createdAt = LocalDateTime.now();
    }

    public Event() {
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public LocalDateTime getEventDate() {
        return eventDate;
    }

    public void setEventDate(LocalDateTime eventDate) {
        this.eventDate = eventDate;
    }

    public Integer getCapacity() {
        return capacity;
    }

    public void setCapacity(Integer capacity) {
        this.capacity = capacity;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public User getOrganizer() {
        return organizer;
    }

    public void setOrganizer(User organizer) {
        this.organizer = organizer;
    }
    
    

    public String getBannerImageUrl() {
        return bannerImageUrl;
    }

    public void setBannerImageUrl(String bannerImageUrl) {
        this.bannerImageUrl = bannerImageUrl;
    }

    public String getShortDescription() {
        return shortDescription;
    }

    public void setShortDescription(String shortDescription) {
        this.shortDescription = shortDescription;
    }

    public String getOrganizerInformation() {
        return organizerInformation;
    }

    public void setOrganizerInformation(String organizerInformation) {
        this.organizerInformation = organizerInformation;
    }

    public boolean isLandingPagePublished() {
        return landingPagePublished;
    }

    public void setLandingPagePublished(boolean landingPagePublished) {
        this.landingPagePublished = landingPagePublished;
    }

    public String getStartTime() {
        return startTime;
    }

    public void setStartTime(String startTime) {
        this.startTime = startTime;
    }

    public String getEndTime() {
        return endTime;
    }

    public void setEndTime(String endTime) {
        this.endTime = endTime;
    }

    public String getEventMode() {
        return eventMode;
    }

    public void setEventMode(String eventMode) {
        this.eventMode = eventMode;
    }

    public String getContactEmail() {
        return contactEmail;
    }

    public void setContactEmail(String contactEmail) {
        this.contactEmail = contactEmail;
    }

    public String getContactPhone() {
        return contactPhone;
    }

    public void setContactPhone(String contactPhone) {
        this.contactPhone = contactPhone;
    }

    public LocalDateTime getRegistrationStartDate() {
        return registrationStartDate;
    }

    public void setRegistrationStartDate(LocalDateTime registrationStartDate) {
        this.registrationStartDate = registrationStartDate;
    }

    public LocalDateTime getRegistrationEndDate() {
        return registrationEndDate;
    }

    public void setRegistrationEndDate(LocalDateTime registrationEndDate) {
        this.registrationEndDate = registrationEndDate;
    }

    public boolean isRegistrationsClosed() {
        return registrationsClosed;
    }

    public void setRegistrationsClosed(boolean registrationsClosed) {
        this.registrationsClosed = registrationsClosed;
    }

    public String getEventLogoUrl() {
        return eventLogoUrl;
    }

    public void setEventLogoUrl(String eventLogoUrl) {
        this.eventLogoUrl = eventLogoUrl;
    }

    public String getLandingTemplate() {
        return landingTemplate;
    }

    public void setLandingTemplate(String landingTemplate) {
        this.landingTemplate = landingTemplate;
    }

    public String getPrimaryColor() {
        return primaryColor;
    }

    public void setPrimaryColor(String primaryColor) {
        this.primaryColor = primaryColor;
    }

    public String getAccentColor() {
        return accentColor;
    }

    public void setAccentColor(String accentColor) {
        this.accentColor = accentColor;
    }

    public String getFontFamily() {
        return fontFamily;
    }

    public void setFontFamily(String fontFamily) {
        this.fontFamily = fontFamily;
    }

    public String getHeroHeading() {
        return heroHeading;
    }

    public void setHeroHeading(String heroHeading) {
        this.heroHeading = heroHeading;
    }

    public String getHighlights() {
        return highlights;
    }

    public void setHighlights(String highlights) {
        this.highlights = highlights;
    }

    public String getRejectionReason() {
        return rejectionReason;
    }

    public void setRejectionReason(String rejectionReason) {
        this.rejectionReason = rejectionReason;
    }
}
