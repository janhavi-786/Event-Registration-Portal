package com.eventhub.dao;

import com.eventhub.config.DB;
import com.eventhub.model.Event;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class EventDAO {
    public List<Event> list(String q, String category, String date) throws SQLException {
        StringBuilder sb = new StringBuilder();
        sb.append("SELECT id,title,category,description,event_date,event_time,venue,price,image_url FROM events WHERE 1=1");
        List<Object> params = new ArrayList<>();
        if (q != null && !q.isEmpty()) { sb.append(" AND title LIKE ?"); params.add("%"+q+"%"); }
        if (category != null && !category.isEmpty()) { sb.append(" AND category = ?"); params.add(category); }
        if (date != null && !date.isEmpty()) { sb.append(" AND event_date = ?"); params.add(java.sql.Date.valueOf(date)); }
        sb.append(" ORDER BY event_date ASC, event_time ASC");
        try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(sb.toString())) {
            for (int i=0;i<params.size();i++) ps.setObject(i+1, params.get(i));
            try (ResultSet rs = ps.executeQuery()) {
                List<Event> out = new ArrayList<>();
                while (rs.next()) {
                    Event e = new Event();
                    e.setId(rs.getLong("id"));
                    e.setTitle(rs.getString("title"));
                    e.setCategory(rs.getString("category"));
                    e.setDescription(rs.getString("description"));
                    e.setEventDate(rs.getDate("event_date"));
                    e.setEventTime(rs.getTime("event_time"));
                    e.setVenue(rs.getString("venue"));
                    e.setPrice(rs.getBigDecimal("price"));
                    e.setImageUrl(rs.getString("image_url"));
                    out.add(e);
                }
                return out;
            }
        }
    }

    public Event get(long id) throws SQLException {
        String sql = "SELECT id,title,category,description,event_date,event_time,venue,price,image_url FROM events WHERE id=?";
        try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Event e = new Event();
                    e.setId(rs.getLong("id"));
                    e.setTitle(rs.getString("title"));
                    e.setCategory(rs.getString("category"));
                    e.setDescription(rs.getString("description"));
                    e.setEventDate(rs.getDate("event_date"));
                    e.setEventTime(rs.getTime("event_time"));
                    e.setVenue(rs.getString("venue"));
                    e.setPrice(rs.getBigDecimal("price"));
                    e.setImageUrl(rs.getString("image_url"));
                    return e;
                }
            }
        }
        return null;
    }
}
