package com.vts.pfms.print.dao;

import java.util.List;

import org.springframework.stereotype.Repository;

import com.vts.pfms.print.model.ProjectExpenditureHead;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

@Repository
public class ExpenditureHeadDaoImpl implements ExpenditureHeadDao {

	@PersistenceContext
	private EntityManager manager;

	@Override
	public List<ProjectExpenditureHead> findActiveByProjectId(Long projectId) throws Exception {
		return manager.createQuery(
				  "SELECT p FROM ProjectExpenditureHead p "
				+ "WHERE p.projectId = :projectId "
				+ "AND p.isActive = 1 "
				+ "ORDER BY p.rowOrder",
				ProjectExpenditureHead.class)
			.setParameter("projectId", projectId)
			.getResultList();
	}

	@Override
	public void save(ProjectExpenditureHead row) throws Exception {
		manager.persist(row);
	}
}
