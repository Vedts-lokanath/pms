package com.vts.pfms.print.service;

import java.util.List;

import org.springframework.web.multipart.MultipartFile;

import com.vts.pfms.print.model.ProjectExpenditureHead;

public interface ExpenditureHeadService {

	/** Saves the file only if it is fully correct. Returns the errors; an empty list means saved. */
	List<String> upload(Long projectId, MultipartFile file, String username) throws Exception;

	List<ProjectExpenditureHead> getActiveRows(Long projectId) throws Exception;
}
