package com.vts.pfms.print.service;

import java.io.InputStream;
import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.vts.pfms.print.dao.ExpenditureHeadDao;
import com.vts.pfms.print.model.ProjectExpenditureHead;

@Service
public class ExpenditureHeadServiceImpl implements ExpenditureHeadService {

	private static final long MAX_FILE_SIZE = 2 * 1024 * 1024;   // 2 MB

	@Autowired
	private ExpenditureHeadDao dao;

	@Override
	@Transactional(rollbackFor = Exception.class)
	public List<String> upload(Long projectId, MultipartFile file, String username) throws Exception {
		if (file == null || file.isEmpty()) {
			return List.of("Please choose an Excel file");
		}
		String name = file.getOriginalFilename() != null ? file.getOriginalFilename() : "";
		if (!name.toLowerCase().endsWith(".xlsx")) {
			return List.of("Only .xlsx files are accepted");
		}
		if (file.getSize() > MAX_FILE_SIZE) {
			return List.of("The file must be smaller than 2 MB");
		}

		ExpenditureHeadExcel.Result result;
		try (InputStream in = file.getInputStream()) {
			result = ExpenditureHeadExcel.parse(in);
		}
		if (!result.errors.isEmpty()) {
			return result.errors;                 // nothing is changed in the database
		}

		LocalDateTime now = LocalDateTime.now();

		// keep the previous upload as history
		for (ProjectExpenditureHead old : dao.findActiveByProjectId(projectId)) {
			old.setIsActive(0);
			old.setModifiedBy(username);
			old.setModifiedDate(now);
		}

		String fileName = name.length() > 255 ? name.substring(name.length() - 255) : name;
		for (ProjectExpenditureHead row : result.rows) {
			row.setProjectId(projectId);
			row.setFileName(fileName);
			row.setCreatedBy(username);
			row.setCreatedDate(now);
			row.setIsActive(1);
			dao.save(row);
		}
		return List.of();
	}

	@Override
	public List<ProjectExpenditureHead> getActiveRows(Long projectId) throws Exception {
		return dao.findActiveByProjectId(projectId);
	}
}
