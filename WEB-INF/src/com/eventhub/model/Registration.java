package com.eventhub.model;

import java.time.Instant;

public class Registration {
    private long id;
    private String regCode;
    private long eventId;
    private Long userId;
    private String name;
    private String email;
    private String mobile;
    private String college;
    private String notes;
    private Instant createdAt;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public String getRegCode() { return regCode; }
    public void setRegCode(String regCode) { this.regCode = regCode; }
    public long getEventId() { return eventId; }
    public void setEventId(long eventId) { this.eventId = eventId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getMobile() { return mobile; }
    public void setMobile(String mobile) { this.mobile = mobile; }
    public String getCollege() { return college; }
    public void setCollege(String college) { this.college = college; }
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
