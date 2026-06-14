// ============================================================
//  CLINICAL TRIAL MANAGEMENT SYSTEM (CTMS)
//  Java Swing GUI — Main Application
//  File: CTMSApp.java
//
//  Compile:  javac -cp ojdbc11.jar CTMSApp.java
//  Run:      java  -cp .:ojdbc11.jar CTMSApp
//            (Windows: java -cp .;ojdbc11.jar CTMSApp)
// ============================================================

import javax.swing.*;
import javax.swing.border.*;
import javax.swing.table.*;
import java.awt.*;
import java.awt.event.*;
import java.sql.*;

public class CTMSApp extends JFrame {

    // ── Database connection (configure before running) ──────
    private static final String DB_URL  = "jdbc:oracle:thin:@localhost:1521:xe";
    private static final String DB_USER = "your_username";
    private static final String DB_PASS = "your_password";

    // ── Shared connection ────────────────────────────────────
    private Connection conn;

    // ── Color palette ────────────────────────────────────────
    private static final Color CLR_BG       = new Color(13,  17,  23);   // near-black
    private static final Color CLR_PANEL    = new Color(22,  33,  45);   // dark navy
    private static final Color CLR_SIDEBAR  = new Color(17,  25,  35);   // darker navy
    private static final Color CLR_ACCENT   = new Color(0,  168, 232);   // medical blue
    private static final Color CLR_ACCENT2  = new Color(0,  220, 130);   // success green
    private static final Color CLR_DANGER   = new Color(220, 60,  60);   // alert red
    private static final Color CLR_TEXT     = new Color(220, 230, 240);  // light text
    private static final Color CLR_SUBTEXT  = new Color(120, 145, 170);  // muted text
    private static final Color CLR_ROW_ODD  = new Color(25,  38,  52);
    private static final Color CLR_ROW_EVEN = new Color(20,  30,  42);
    private static final Color CLR_HEADER   = new Color(0,  100, 160);

    private JPanel contentPanel;
    private CardLayout cardLayout;
    private JLabel statusLabel;

    // ── Entry point ──────────────────────────────────────────
    public static void main(String[] args) {
        try { UIManager.setLookAndFeel(UIManager.getCrossPlatformLookAndFeelClassName()); }
        catch (Exception ignored) {}
        SwingUtilities.invokeLater(() -> new CTMSApp().setVisible(true));
    }

    // ── Constructor ──────────────────────────────────────────
    public CTMSApp() {
        setTitle("Clinical Trial Management System — CTMS");
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setSize(1280, 780);
        setMinimumSize(new Dimension(1024, 600));
        setLocationRelativeTo(null);
        getContentPane().setBackground(CLR_BG);

        connectToDatabase();
        buildUI();
    }

    // ── Database connection ──────────────────────────────────
    private void connectToDatabase() {
        try {
            Class.forName("oracle.jdbc.OracleDriver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        } catch (Exception e) {
            // Allow GUI to open without DB so you can design/test first
            System.err.println("DB connection failed: " + e.getMessage());
            conn = null;
        }
    }

    // ── Build full UI ────────────────────────────────────────
    private void buildUI() {
        setLayout(new BorderLayout());

        // Header bar
        add(buildHeader(), BorderLayout.NORTH);

        // Sidebar + content
        JSplitPane split = new JSplitPane(JSplitPane.HORIZONTAL_SPLIT,
                buildSidebar(), buildContent());
        split.setDividerLocation(220);
        split.setDividerSize(2);
        split.setBorder(null);
        split.setBackground(CLR_BG);
        add(split, BorderLayout.CENTER);

        // Status bar
        add(buildStatusBar(), BorderLayout.SOUTH);
    }

    // ── Header ───────────────────────────────────────────────
    private JPanel buildHeader() {
        JPanel h = new JPanel(new BorderLayout());
        h.setBackground(new Color(5, 10, 18));
        h.setPreferredSize(new Dimension(0, 54));
        h.setBorder(BorderFactory.createMatteBorder(0, 0, 1, 0, CLR_ACCENT));

        JLabel logo = new JLabel("  ✚  CTMS  —  Clinical Trial Management System");
        logo.setFont(new Font("Monospaced", Font.BOLD, 15));
        logo.setForeground(CLR_ACCENT);
        h.add(logo, BorderLayout.WEST);

        JLabel dbStatus = new JLabel(
            (conn != null ? "● Connected" : "● Offline") + "   ");
        dbStatus.setForeground(conn != null ? CLR_ACCENT2 : CLR_DANGER);
        dbStatus.setFont(new Font("Monospaced", Font.PLAIN, 12));
        h.add(dbStatus, BorderLayout.EAST);
        return h;
    }

    // ── Sidebar ──────────────────────────────────────────────
    private JPanel buildSidebar() {
        JPanel sb = new JPanel();
        sb.setLayout(new BoxLayout(sb, BoxLayout.Y_AXIS));
        sb.setBackground(CLR_SIDEBAR);
        sb.setPreferredSize(new Dimension(220, 0));
        sb.setBorder(BorderFactory.createMatteBorder(0, 0, 0, 1,
                new Color(30, 50, 70)));

        sb.add(sideSection("OVERVIEW"));
        sb.add(navBtn("🏠  Dashboard",        "dashboard"));
        sb.add(navBtn("📊  Audit Log",         "auditlog"));

        sb.add(sideSection("PEOPLE"));
        sb.add(navBtn("🏥  Trial Sites",       "trialsites"));
        sb.add(navBtn("👨‍⚕️  Investigators",    "investigators"));
        sb.add(navBtn("🧑  Participants",       "participants"));

        sb.add(sideSection("TRIALS"));
        sb.add(navBtn("🔬  Clinical Trials",   "trials"));
        sb.add(navBtn("💊  Treatment Arms",    "arms"));
        sb.add(navBtn("📋  Enrollments",       "enrollments"));

        sb.add(sideSection("CLINICAL DATA"));
        sb.add(navBtn("📅  Visits",            "visits"));
        sb.add(navBtn("🧪  Lab Results",       "labresults"));
        sb.add(navBtn("⚠️  Adverse Events",    "adverseevents"));
        sb.add(navBtn("💊  Concomitant Meds",  "conmeds"));

        sb.add(sideSection("REGULATORY"));
        sb.add(navBtn("📝  Amendments",        "amendments"));
        sb.add(navBtn("👤  System Users",      "systemusers"));

        sb.add(Box.createVerticalGlue());
        return sb;
    }

    private JLabel sideSection(String text) {
        JLabel lbl = new JLabel("  " + text);
        lbl.setFont(new Font("Monospaced", Font.BOLD, 10));
        lbl.setForeground(CLR_SUBTEXT);
        lbl.setBorder(new EmptyBorder(14, 0, 4, 0));
        lbl.setAlignmentX(LEFT_ALIGNMENT);
        lbl.setMaximumSize(new Dimension(220, 28));
        return lbl;
    }

    private JButton navBtn(String label, String card) {
        JButton btn = new JButton(label);
        btn.setFont(new Font("SansSerif", Font.PLAIN, 13));
        btn.setForeground(CLR_TEXT);
        btn.setBackground(CLR_SIDEBAR);
        btn.setOpaque(true);
        btn.setBorderPainted(false);
        btn.setFocusPainted(false);
        btn.setHorizontalAlignment(SwingConstants.LEFT);
        btn.setBorder(new EmptyBorder(7, 18, 7, 8));
        btn.setMaximumSize(new Dimension(220, 36));
        btn.setAlignmentX(LEFT_ALIGNMENT);
        btn.setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));

        btn.addMouseListener(new MouseAdapter() {
            public void mouseEntered(MouseEvent e) {
                btn.setBackground(new Color(0, 80, 130));
                btn.setForeground(Color.WHITE);
            }
            public void mouseExited(MouseEvent e) {
                btn.setBackground(CLR_SIDEBAR);
                btn.setForeground(CLR_TEXT);
            }
        });
        btn.addActionListener(e -> {
            cardLayout.show(contentPanel, card);
            setStatus("Viewing: " + label.replaceAll("[^a-zA-Z ]","").trim());
        });
        return btn;
    }

    // ── Content area ─────────────────────────────────────────
    private JPanel buildContent() {
        cardLayout  = new CardLayout();
        contentPanel = new JPanel(cardLayout);
        contentPanel.setBackground(CLR_BG);

        contentPanel.add(buildDashboard(),          "dashboard");
        contentPanel.add(buildTablePanel("SELECT site_id, site_name, city, country, contact_phone, TO_CHAR(approval_date,'DD-MON-YYYY') approval_date FROM TrialSite ORDER BY city",
            new String[]{"ID","Site Name","City","Country","Phone","Approval Date"},
            "Trial Sites", "🏥", false, "TrialSite"), "trialsites");

        contentPanel.add(buildTablePanel(
            "SELECT i.investigator_id, i.full_name, i.email, i.role_type, ts.site_name, i.is_active FROM Investigator i JOIN TrialSite ts ON i.site_id=ts.site_id ORDER BY i.role_type, i.full_name",
            new String[]{"ID","Name","Email","Role","Site","Active"},
            "Investigators", "👨‍⚕️", false, null), "investigators");

        contentPanel.add(buildTablePanel(
            "SELECT participant_id, TO_CHAR(dob,'DD-MON-YYYY') dob, gender, screening_status, site_id, TO_CHAR(consent_date,'DD-MON-YYYY') consent_date FROM Participant ORDER BY participant_id",
            new String[]{"ID","DOB","Gender","Status","Site ID","Consent Date"},
            "Participants", "🧑", true, "Participant"), "participants");

        contentPanel.add(buildTablePanel(
            "SELECT trial_id, trial_code, title, phase, status, TO_CHAR(start_date,'DD-MON-YYYY') start_date FROM ClinicalTrial ORDER BY start_date DESC",
            new String[]{"ID","Code","Title","Phase","Status","Start Date"},
            "Clinical Trials", "🔬", false, null), "trials");

        contentPanel.add(buildTablePanel(
            "SELECT ta.arm_id, ct.trial_code, ta.arm_name, ta.arm_type, NVL(TO_CHAR(ta.dosage_mg),'Placebo') dosage, ta.max_participants FROM TreatmentArm ta JOIN ClinicalTrial ct ON ta.trial_id=ct.trial_id ORDER BY ct.trial_code",
            new String[]{"ID","Trial","Arm Name","Type","Dosage","Max Pts"},
            "Treatment Arms", "💊", false, null), "arms");

        contentPanel.add(buildTablePanel(
            "SELECT e.enrollment_id, p.participant_id, ct.trial_code, ta.arm_name, e.randomization_code, e.status, TO_CHAR(e.enrollment_date,'DD-MON-YYYY') enr_date FROM Enrollment e JOIN Participant p ON e.participant_id=p.participant_id JOIN ClinicalTrial ct ON e.trial_id=ct.trial_id JOIN TreatmentArm ta ON e.arm_id=ta.arm_id ORDER BY ct.trial_code",
            new String[]{"Enr ID","Participant","Trial","Arm","Rand Code","Status","Date"},
            "Enrollments", "📋", false, null), "enrollments");

        contentPanel.add(buildTablePanel(
            "SELECT v.visit_id, e.randomization_code, v.visit_number, v.visit_type, TO_CHAR(v.scheduled_date,'DD-MON-YYYY') sched, TO_CHAR(v.actual_date,'DD-MON-YYYY') actual, i.full_name conductor FROM Visit v JOIN Enrollment e ON v.enrollment_id=e.enrollment_id JOIN Investigator i ON v.conducted_by=i.investigator_id ORDER BY v.scheduled_date",
            new String[]{"ID","Rand Code","#","Type","Scheduled","Actual","Conducted By"},
            "Visits", "📅", false, null), "visits");

        contentPanel.add(buildTablePanel(
            "SELECT lr.result_id, lr.test_name, lr.value, lr.unit, lr.normal_range_low, lr.normal_range_high, lr.is_abnormal, TO_CHAR(lr.recorded_at,'DD-MON-YYYY HH24:MI') recorded FROM LabResult lr ORDER BY lr.recorded_at DESC",
            new String[]{"ID","Test","Value","Unit","Low","High","Abnormal","Recorded At"},
            "Lab Results", "🧪", false, null), "labresults");

        contentPanel.add(buildTablePanel(
            "SELECT ae.event_id, ae.severity, ae.is_serious, ae.causality, TO_CHAR(ae.onset_date,'DD-MON-YYYY') onset, TO_CHAR(ae.resolved_date,'DD-MON-YYYY') resolved, i.full_name reporter FROM AdverseEvent ae JOIN Investigator i ON ae.reported_by=i.investigator_id ORDER BY ae.onset_date DESC",
            new String[]{"ID","Severity","Serious","Causality","Onset","Resolved","Reported By"},
            "Adverse Events", "⚠️", false, null), "adverseevents");

        contentPanel.add(buildTablePanel(
            "SELECT cm.med_id, cm.drug_name, cm.dose, TO_CHAR(cm.start_date,'DD-MON-YYYY') start_date, TO_CHAR(cm.end_date,'DD-MON-YYYY') end_date, e.randomization_code FROM ConcomitantMed cm JOIN Enrollment e ON cm.enrollment_id=e.enrollment_id ORDER BY cm.drug_name",
            new String[]{"ID","Drug","Dose","Start","End","Rand Code"},
            "Concomitant Medications", "💊", false, null), "conmeds");

        contentPanel.add(buildTablePanel(
            "SELECT pa.amendment_id, ct.trial_code, pa.version_number, rb.body_name approved_by, TO_CHAR(pa.approval_date,'DD-MON-YYYY') approval_date FROM ProtocolAmendment pa JOIN ClinicalTrial ct ON pa.trial_id=ct.trial_id JOIN RegulatoryBody rb ON pa.regulatory_body_id=rb.body_id ORDER BY ct.trial_code, pa.version_number",
            new String[]{"ID","Trial","Version","Approved By","Approval Date"},
            "Protocol Amendments", "📝", false, null), "amendments");

        contentPanel.add(buildTablePanel(
            "SELECT user_id, username, role_type, TO_CHAR(last_login,'DD-MON-YYYY HH24:MI') last_login, NVL(TO_CHAR(investigator_id),'—') investigator FROM SystemUser ORDER BY username",
            new String[]{"ID","Username","Role","Last Login","Investigator ID"},
            "System Users", "👤", false, null), "systemusers");

        contentPanel.add(buildTablePanel(
            "SELECT log_id, table_name, record_id, action, changed_by, TO_CHAR(changed_at,'DD-MON-YYYY HH24:MI') changed_at, ip_address FROM AuditLog ORDER BY changed_at DESC",
            new String[]{"ID","Table","Record ID","Action","Changed By","Changed At","IP"},
            "Audit Log", "📊", false, null), "auditlog");

        return contentPanel;
    }

    // ── Dashboard panel ──────────────────────────────────────
    private JPanel buildDashboard() {
        JPanel p = new JPanel(new BorderLayout(0, 0));
        p.setBackground(CLR_BG);
        p.setBorder(new EmptyBorder(24, 28, 24, 28));

        JLabel title = new JLabel("Dashboard  —  System Overview");
        title.setFont(new Font("SansSerif", Font.BOLD, 20));
        title.setForeground(CLR_TEXT);
        title.setBorder(new EmptyBorder(0, 0, 20, 0));
        p.add(title, BorderLayout.NORTH);

        JPanel cards = new JPanel(new GridLayout(2, 3, 16, 16));
        cards.setBackground(CLR_BG);

        cards.add(statCard("Trial Sites",      "SELECT COUNT(*) FROM TrialSite",         "🏥", CLR_ACCENT));
        cards.add(statCard("Active Trials",    "SELECT COUNT(*) FROM ClinicalTrial WHERE status='Active'", "🔬", CLR_ACCENT2));
        cards.add(statCard("Investigators",    "SELECT COUNT(*) FROM Investigator WHERE is_active='Y'", "👨‍⚕️", new Color(180,120,255)));
        cards.add(statCard("Participants",     "SELECT COUNT(*) FROM Participant",         "🧑", new Color(255,180,60)));
        cards.add(statCard("Enrollments",      "SELECT COUNT(*) FROM Enrollment WHERE status='Active'", "📋", CLR_ACCENT));
        cards.add(statCard("Adverse Events",   "SELECT COUNT(*) FROM AdverseEvent WHERE is_serious='Y'", "⚠️", CLR_DANGER));

        p.add(cards, BorderLayout.CENTER);

        JLabel hint = new JLabel("← Select a section from the sidebar to view data");
        hint.setForeground(CLR_SUBTEXT);
        hint.setFont(new Font("SansSerif", Font.ITALIC, 12));
        hint.setBorder(new EmptyBorder(20, 0, 0, 0));
        p.add(hint, BorderLayout.SOUTH);
        return p;
    }

    private JPanel statCard(String label, String sql, String icon, Color accent) {
        JPanel card = new JPanel(new BorderLayout(8, 6));
        card.setBackground(CLR_PANEL);
        card.setBorder(BorderFactory.createCompoundBorder(
            BorderFactory.createMatteBorder(0, 3, 0, 0, accent),
            new EmptyBorder(16, 16, 16, 16)));

        JLabel ico = new JLabel(icon + "  " + label);
        ico.setFont(new Font("SansSerif", Font.PLAIN, 13));
        ico.setForeground(CLR_SUBTEXT);
        card.add(ico, BorderLayout.NORTH);

        String val = "—";
        if (conn != null) {
            try (Statement st = conn.createStatement();
                 ResultSet rs = st.executeQuery(sql)) {
                if (rs.next()) val = String.valueOf(rs.getInt(1));
            } catch (SQLException e) { val = "ERR"; }
        }

        JLabel num = new JLabel(val);
        num.setFont(new Font("Monospaced", Font.BOLD, 36));
        num.setForeground(accent);
        card.add(num, BorderLayout.CENTER);
        return card;
    }

    // ── Generic table panel ───────────────────────────────────
    private JPanel buildTablePanel(String sql, String[] cols, String title,
                                   String icon, boolean showAddForm, String insertTable) {
        JPanel main = new JPanel(new BorderLayout(0, 0));
        main.setBackground(CLR_BG);
        main.setBorder(new EmptyBorder(20, 24, 20, 24));

        // Title bar
        JPanel titleBar = new JPanel(new BorderLayout());
        titleBar.setBackground(CLR_BG);
        JLabel titleLbl = new JLabel(icon + "  " + title);
        titleLbl.setFont(new Font("SansSerif", Font.BOLD, 18));
        titleLbl.setForeground(CLR_TEXT);
        titleLbl.setBorder(new EmptyBorder(0, 0, 14, 0));
        titleBar.add(titleLbl, BorderLayout.WEST);

        // Refresh button
        JButton refresh = styledBtn("⟳  Refresh", CLR_ACCENT);
        DefaultTableModel model = new DefaultTableModel(cols, 0) {
            public boolean isCellEditable(int r, int c) { return false; }
        };
        refresh.addActionListener(e -> loadTable(model, sql));
        titleBar.add(refresh, BorderLayout.EAST);
        main.add(titleBar, BorderLayout.NORTH);

        // Table
        JTable table = new JTable(model);
        styleTable(table);
        JScrollPane scroll = new JScrollPane(table);
        scroll.setBackground(CLR_PANEL);
        scroll.setBorder(BorderFactory.createLineBorder(new Color(30,55,80)));
        scroll.getViewport().setBackground(CLR_ROW_ODD);
        main.add(scroll, BorderLayout.CENTER);

        // Optional add-participant form
        if (showAddForm && insertTable != null) {
            main.add(buildAddParticipantForm(model, sql), BorderLayout.SOUTH);
        }

        // Load data
        loadTable(model, sql);
        return main;
    }

    // ── Load data into table model ───────────────────────────
    private void loadTable(DefaultTableModel model, String sql) {
        model.setRowCount(0);
        if (conn == null) {
            model.addRow(new Object[]{"No database connection"});
            setStatus("Offline — configure DB_URL, DB_USER, DB_PASS");
            return;
        }
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            ResultSetMetaData meta = rs.getMetaData();
            int colCount = meta.getColumnCount();
            while (rs.next()) {
                Object[] row = new Object[colCount];
                for (int i = 0; i < colCount; i++) row[i] = rs.getString(i + 1);
                model.addRow(row);
            }
            setStatus("Loaded " + model.getRowCount() + " rows.");
        } catch (SQLException e) {
            setStatus("Query error: " + e.getMessage());
        }
    }

    // ── Add-participant quick form ────────────────────────────
    private JPanel buildAddParticipantForm(DefaultTableModel model, String sql) {
        JPanel form = new JPanel(new FlowLayout(FlowLayout.LEFT, 10, 10));
        form.setBackground(CLR_PANEL);
        form.setBorder(BorderFactory.createTitledBorder(
            BorderFactory.createLineBorder(CLR_ACCENT),
            "  Add Participant  ",
            TitledBorder.LEFT, TitledBorder.TOP,
            new Font("SansSerif", Font.BOLD, 12), CLR_ACCENT));

        JTextField dobField    = formField("DOB (YYYY-MM-DD)");
        JComboBox<String> genderBox = new JComboBox<>(new String[]{"M","F","O"});
        styleCombo(genderBox);
        JComboBox<String> statusBox = new JComboBox<>(new String[]{"Pending","Passed","Failed","Withdrawn"});
        styleCombo(statusBox);
        JTextField siteField   = formField("Site ID");
        JTextField consentField= formField("Consent Date (YYYY-MM-DD)");

        form.add(new JLabel("<html><font color='#78A0B0'>DOB:</font></html>"));
        form.add(dobField);
        form.add(new JLabel("<html><font color='#78A0B0'>Gender:</font></html>"));
        form.add(genderBox);
        form.add(new JLabel("<html><font color='#78A0B0'>Status:</font></html>"));
        form.add(statusBox);
        form.add(new JLabel("<html><font color='#78A0B0'>Site ID:</font></html>"));
        form.add(siteField);
        form.add(new JLabel("<html><font color='#78A0B0'>Consent:</font></html>"));
        form.add(consentField);

        JButton addBtn = styledBtn("+ Add", CLR_ACCENT2);
        addBtn.addActionListener(e -> {
            if (conn == null) { setStatus("No DB connection."); return; }
            String dob     = dobField.getText().trim();
            String gender  = (String)genderBox.getSelectedItem();
            String status  = (String)statusBox.getSelectedItem();
            String siteStr = siteField.getText().trim();
            String consent = consentField.getText().trim();

            if (dob.isEmpty() || siteStr.isEmpty()) {
                setStatus("DOB and Site ID are required.");
                return;
            }
            String insertSql =
                "INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date) " +
                "VALUES (TO_DATE('" + dob + "','YYYY-MM-DD'), '" + gender + "', '" + status + "', " +
                siteStr + ", " +
                (consent.isEmpty() ? "NULL" : "TO_DATE('" + consent + "','YYYY-MM-DD')") + ")";
            try (Statement st = conn.createStatement()) {
                st.executeUpdate(insertSql);
                conn.commit();
                setStatus("Participant added successfully.");
                loadTable(model, sql);
                dobField.setText(""); siteField.setText(""); consentField.setText("");
            } catch (SQLException ex) {
                setStatus("Insert error: " + ex.getMessage());
            }
        });
        form.add(addBtn);
        return form;
    }

    // ── Style helpers ────────────────────────────────────────
    private void styleTable(JTable t) {
        t.setBackground(CLR_ROW_ODD);
        t.setForeground(CLR_TEXT);
        t.setFont(new Font("Monospaced", Font.PLAIN, 12));
        t.setRowHeight(26);
        t.setGridColor(new Color(30, 50, 70));
        t.setSelectionBackground(new Color(0, 100, 170));
        t.setSelectionForeground(Color.WHITE);
        t.setShowHorizontalLines(true);
        t.setShowVerticalLines(false);
        t.setAutoCreateRowSorter(true);
        t.setFillsViewportHeight(true);

        JTableHeader header = t.getTableHeader();
        header.setBackground(CLR_HEADER);
        header.setForeground(Color.WHITE);
        header.setFont(new Font("SansSerif", Font.BOLD, 12));
        header.setPreferredSize(new Dimension(0, 32));

        // Alternating rows renderer
        t.setDefaultRenderer(Object.class, new DefaultTableCellRenderer() {
            public Component getTableCellRendererComponent(JTable tbl, Object val,
                    boolean sel, boolean foc, int row, int col) {
                super.getTableCellRendererComponent(tbl, val, sel, foc, row, col);
                if (!sel) setBackground(row % 2 == 0 ? CLR_ROW_EVEN : CLR_ROW_ODD);
                setForeground(CLR_TEXT);
                setBorder(new EmptyBorder(0, 8, 0, 8));
                return this;
            }
        });
    }

    private JTextField formField(String placeholder) {
        JTextField f = new JTextField(12);
        f.setBackground(new Color(30, 45, 60));
        f.setForeground(CLR_TEXT);
        f.setCaretColor(CLR_ACCENT);
        f.setBorder(BorderFactory.createCompoundBorder(
            BorderFactory.createLineBorder(new Color(40, 70, 100)),
            new EmptyBorder(4, 8, 4, 8)));
        f.setFont(new Font("SansSerif", Font.PLAIN, 12));
        f.setToolTipText(placeholder);
        return f;
    }

    private void styleCombo(JComboBox<String> c) {
        c.setBackground(new Color(30, 45, 60));
        c.setForeground(CLR_TEXT);
        c.setFont(new Font("SansSerif", Font.PLAIN, 12));
    }

    private JButton styledBtn(String text, Color accent) {
        JButton b = new JButton(text);
        b.setBackground(accent);
        b.setForeground(Color.WHITE);
        b.setFont(new Font("SansSerif", Font.BOLD, 12));
        b.setBorder(new EmptyBorder(7, 16, 7, 16));
        b.setFocusPainted(false);
        b.setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
        b.setOpaque(true);
        b.setBorderPainted(false);
        return b;
    }

    // ── Status bar ───────────────────────────────────────────
    private JPanel buildStatusBar() {
        JPanel bar = new JPanel(new BorderLayout());
        bar.setBackground(new Color(5, 10, 18));
        bar.setPreferredSize(new Dimension(0, 28));
        bar.setBorder(BorderFactory.createMatteBorder(1, 0, 0, 0, new Color(30, 50, 70)));
        statusLabel = new JLabel("  Ready");
        statusLabel.setFont(new Font("Monospaced", Font.PLAIN, 11));
        statusLabel.setForeground(CLR_SUBTEXT);
        bar.add(statusLabel, BorderLayout.WEST);
        return bar;
    }

    private void setStatus(String msg) {
        statusLabel.setText("  " + msg);
    }
}
