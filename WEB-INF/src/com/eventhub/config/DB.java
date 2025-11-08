package com.eventhub.config;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;
import java.util.UUID;

public class DB {
    private static String url;
    private static String user;
    private static String pass;
    private static String driver;
    private static volatile boolean inited = false;

    private static void init() {
        if (inited) return;
        synchronized (DB.class) {
            if (inited) return;
            try (InputStream is = DB.class.getClassLoader().getResourceAsStream("db.properties")) {
                Properties p = new Properties();
                if (is != null) p.load(is);
                url = p.getProperty("jdbc.url", "jdbc:mysql://localhost:3306/events_portal?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC");
                user = p.getProperty("jdbc.username", "root");
                pass = p.getProperty("jdbc.password", "");
                driver = p.getProperty("jdbc.driver", "com.mysql.cj.jdbc.Driver");
                try {
                    Class.forName(driver);
                } catch (ClassNotFoundException e) {
                }
                inited = true;
            } catch (Exception e) {
                inited = true;
            }
        }
    }

    public static Connection getConnection() throws SQLException {
        init();
        return DriverManager.getConnection(url, user, pass);
        
    }

    public static String generateRegCode() {
        String u = UUID.randomUUID().toString().replace("-", "");
        return "REG" + u.substring(0, 10).toUpperCase();
    }
}
