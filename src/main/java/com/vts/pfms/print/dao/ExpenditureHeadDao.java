package com.vts.pfms.print.dao;

import java.util.List;

import com.vts.pfms.print.model.ProjectExpenditureHead;

public interface ExpenditureHeadDao {

	List<ProjectExpenditureHead> findActiveByProjectId(Long projectId) throws Exception;

	void save(ProjectExpenditureHead row) throws Exception;
}
