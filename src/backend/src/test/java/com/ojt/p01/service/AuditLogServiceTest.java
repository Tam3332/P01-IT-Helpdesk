package com.ojt.p01.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.ojt.p01.dto.response.AuditLogResponse;
import com.ojt.p01.dto.response.PageResponse;
import com.ojt.p01.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class AuditLogServiceTest {

    @TempDir
    Path tempDir;

    @Test
    void getAuditLogs_formatsReopenRejectedApprovedAndRequestedLabels() throws Exception {
        Path logFile = tempDir.resolve("audit_events.jsonl");
        String lines = String.join("\n",
                "{\"timestamp\":\"2026-11-29T10:00:00Z\",\"event_type\":\"REOPEN_REQUESTED\",\"action\":\"REOPEN_REQUEST\",\"outcome\":\"SUCCESS\",\"target_type\":\"TICKET\",\"target_id\":\"HD-2026-0001\",\"role\":\"EMPLOYEE\"}",
                "{\"timestamp\":\"2026-11-29T10:05:00Z\",\"event_type\":\"REOPEN_APPROVED\",\"action\":\"REOPEN_APPROVE\",\"outcome\":\"SUCCESS\",\"target_type\":\"TICKET\",\"target_id\":\"HD-2026-0001\",\"role\":\"IT_MANAGER\"}",
                "{\"timestamp\":\"2026-11-29T10:10:00Z\",\"event_type\":\"REOPEN_REJECTED\",\"action\":\"REOPEN_REJECT\",\"outcome\":\"SUCCESS\",\"target_type\":\"TICKET\",\"target_id\":\"HD-2026-0002\",\"role\":\"IT_MANAGER\"}"
        );
        Files.writeString(logFile, lines, StandardCharsets.UTF_8);

        UserRepository userRepository = mock(UserRepository.class);
        when(userRepository.findAll()).thenReturn(Collections.emptyList());

        AuditLogService service = new AuditLogService(userRepository, new ObjectMapper(), logFile.toString());
        PageResponse<AuditLogResponse> page = service.getAuditLogs(0, 10, null, null);

        List<AuditLogResponse> content = page.content();
        assertEquals(3, content.size());
        // Mới nhất lên đầu
        assertEquals("Từ chối mở lại ticket", content.get(0).action());
        assertEquals("Duyệt mở lại ticket", content.get(1).action());
        assertEquals("Gửi yêu cầu mở lại ticket", content.get(2).action());
    }
}
