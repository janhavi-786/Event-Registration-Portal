package com.eventhub.dao;

import com.eventhub.config.DB;
import com.eventhub.model.Registration;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class RegistrationDAO {
    public String create(long eventId, Long userId, String name, String email, String mobile, String college, String notes) throws SQLException {
        String code = DB.generateRegCode();
        String sql = "INSERT INTO registrations(reg_code,event_id,user_id,name,email,mobile,college,notes) VALUES(?,?,?,?,?,?,?,?)";
        try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, code);
            ps.setLong(2, eventId);
            if (userId == null) ps.setNull(3, java.sql.Types.BIGINT); else ps.setLong(3, userId);
            ps.setString(4, name);
            ps.setString(5, email);
            ps.setString(6, mobile);
            ps.setString(7, college);
            ps.setString(8, notes);
            ps.executeUpdate();
        }
        return code;
    }

    public List<Registration> listByEvent(long eventId) throws SQLException {
        String sql = "SELECT id,reg_code,event_id,user_id,name,email,mobile,college,notes,created_at FROM registrations WHERE event_id=? ORDER BY created_at DESC";
        try (Connection c = DB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setLong(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                List<Registration> out = new ArrayList<>();
                while (rs.next()) {
                    Registration r = new Registration();
                    r.setId(rs.getLong("id"));
                    r.setRegCode(rs.getString("reg_code"));
                    r.setEventId(rs.getLong("event_id"));
                    long uid = rs.getLong("user_id");
                    r.setUserId(rs.wasNull()?null:uid);
                    r.setName(rs.getString("name"));
                    r.setEmail(rs.getString("email"));
                    r.setMobile(rs.getString("mobile"));
                    r.setCollege(rs.getString("college"));
                    r.setNotes(rs.getString("notes"));
                    out.add(r);
                }
                return out;
            }
        }
    }
}
