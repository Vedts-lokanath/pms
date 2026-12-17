package com.vts.pfms.print.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;

import com.vts.pfms.print.model.ProjectExpenditureHead;
import com.vts.pfms.print.service.ExpenditureHeadExcel;
import com.vts.pfms.print.service.ExpenditureHeadService;

import jakarta.servlet.http.HttpSession;

@Controller
public class ExpenditureHeadController {

	@Autowired
	private ExpenditureHeadService service;

	/** Blank Excel template. */
	@GetMapping(value = "ExpenditureHeadTemplate.htm")
	public ResponseEntity<byte[]> template() throws Exception {
		return ResponseEntity.ok()
				.header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"ExpenditureHead_Template.xlsx\"")
				.contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
				.body(ExpenditureHeadExcel.createTemplate());
	}

	/** Upload. The data is saved only when the whole file is correct. */
	@PostMapping(value = "ExpenditureHeadUpload.htm", produces = "application/json")
	@ResponseBody
	public Map<String, Object> upload(@RequestParam("projectId") Long projectId,
			@RequestParam("file") MultipartFile file, HttpSession ses) {
		Map<String, Object> res = new HashMap<>();
		try {
			List<String> errors = service.upload(projectId, file, (String) ses.getAttribute("Username"));
			res.put("success", errors.isEmpty());
			res.put("message", errors.isEmpty() ? "Excel uploaded successfully" : "Excel not accepted. Please correct the errors.");
			res.put("errors", errors);
		} catch (Exception e) {
			e.printStackTrace();
			res.put("success", false);
			res.put("message", "Error while saving");
			List<String> detail = new ArrayList<>();
			String reason = e.getMessage();
			detail.add(reason != null && !reason.trim().isEmpty()
					? reason
					: "The Excel file could not be processed by the server.");
			res.put("errors", detail);
		}
		return res;
	}

	/** Saved rows of a project. When nothing is uploaded yet, the heads are returned with blank amounts. */
	@GetMapping(value = "ExpenditureHeadList.htm", produces = "application/json")
	@ResponseBody
	public Map<String, Object> list(@RequestParam("projectId") Long projectId) {
		Map<String, Object> res = new HashMap<>();
		try {
			List<ProjectExpenditureHead> saved = service.getActiveRows(projectId);
			List<Map<String, Object>> rows = new ArrayList<>();
			if (saved.isEmpty()) {
				for (int i = 0; i < ExpenditureHeadExcel.HEADS.length; i++) {
					rows.add(row(ExpenditureHeadExcel.minorHeadOf(i), ExpenditureHeadExcel.HEADS[i], null));
				}
			} else {
				for (ProjectExpenditureHead h : saved) {
					rows.add(row(h.getMinorHead(), h.getHeadName(), h));
				}
			}
			res.put("success", true);
			res.put("uploaded", !saved.isEmpty());
			res.put("rows", rows);
		} catch (Exception e) {
			e.printStackTrace();
			res.put("success", false);
			res.put("message", "Error while loading");
		}
		return res;
	}

	private Map<String, Object> row(String minorHead, String headName, ProjectExpenditureHead h) {
		Map<String, Object> map = new LinkedHashMap<>();
		map.put("minorHead", minorHead);
		map.put("headName", headName);
		map.put("sanctioned", h != null ? h.getSanctioned() : null);
		map.put("expenditure", h != null ? h.getExpenditure() : null);
		map.put("commitment", h != null ? h.getCommitment() : null);
		map.put("inPipeline", h != null ? h.getInPipeline() : null);
		map.put("balance", h != null ? h.getBalance() : null);
		map.put("sanctionedRe", h != null ? h.getSanctionedRe() : null);
		map.put("sanctionedFe", h != null
				? (h.getSanctionedFe() != null ? h.getSanctionedFe() : h.getSanctioned())
				: null);
		map.put("expenditureRe", h != null ? h.getExpenditureRe() : null);
		map.put("expenditureFe", h != null
				? (h.getExpenditureFe() != null ? h.getExpenditureFe() : h.getExpenditure())
				: null);
		map.put("commitmentRe", h != null ? h.getCommitmentRe() : null);
		map.put("commitmentFe", h != null
				? (h.getCommitmentFe() != null ? h.getCommitmentFe() : h.getCommitment())
				: null);
		map.put("inPipelineRe", h != null ? h.getInPipelineRe() : null);
		map.put("inPipelineFe", h != null
				? (h.getInPipelineFe() != null ? h.getInPipelineFe() : h.getInPipeline())
				: null);
		map.put("balanceRe", h != null ? h.getBalanceRe() : null);
		map.put("balanceFe", h != null
				? (h.getBalanceFe() != null ? h.getBalanceFe() : h.getBalance())
				: null);
		return map;
	}
}