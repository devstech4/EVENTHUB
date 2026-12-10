package com.eventhub.dto;

import jakarta.validation.constraints.Size;

public class EventLandingPageRequest {

    @Size(max = 500, message = "Banner image URL cannot exceed 500 characters")
    private String bannerImageUrl;

    @Size(max = 500, message = "Logo URL cannot exceed 500 characters")
    private String eventLogoUrl;

    @Size(max = 1000, message = "Short description cannot exceed 1000 characters")
    private String shortDescription;

    @Size(max = 1000, message = "Organizer information cannot exceed 1000 characters")
    private String organizerInformation;

    @Size(max = 30)
    private String landingTemplate = "CLASSIC";

    @Size(max = 20)
    private String primaryColor = "#2563eb";

    @Size(max = 20)
    private String accentColor = "#0f172a";

    @Size(max = 80)
    private String fontFamily = "Inter, Arial, sans-serif";

    @Size(max = 200)
    private String heroHeading;

    @Size(max = 2000)
    private String highlights;

    private boolean landingPagePublished;

    public String getBannerImageUrl() {
        return bannerImageUrl;
    }

    public void setBannerImageUrl(String bannerImageUrl) {
        this.bannerImageUrl = bannerImageUrl;
    }

    public String getEventLogoUrl() {
        return eventLogoUrl;
    }

    public void setEventLogoUrl(String eventLogoUrl) {
        this.eventLogoUrl = eventLogoUrl;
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

    public boolean isLandingPagePublished() {
        return landingPagePublished;
    }

    public void setLandingPagePublished(boolean landingPagePublished) {
        this.landingPagePublished = landingPagePublished;
    }
}
