package com.vts.pfms.milestone.model;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "milestone_activity_future_progress")
public class MilestoneActivityFutureProgress {
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "milestone_activity_future_progress_id")
	private Long milestoneActivityFutureProgressId;
	
	@Column(name = "schedule_id")
	private Long scheduleId;
	
	@Column(name = "milestone_activity_id")
	private Long milestoneActivityId;
	
	@Column(name = "progress")
	private Long progress;
	
	@Column(name = "remarks")
	private String remarks;
	
	@Column(name = "created_by")
	private String createdBy;
	
	@Column(name = "created_date")
	private LocalDateTime createdDate;
	
	@Column(name = "modified_by")
	private String modifiedBy;
	
	@Column(name = "modified_date")
	private LocalDateTime modifiedDate;
	
	@Column(name = "is_active")
	private Integer isActive;
	
	@Column(name = "proposed_outlay", precision = 12, scale = 2)
	private BigDecimal proposedOutlay;
 
	@Column(name = "actual_outlay", precision = 12, scale = 2)
	private BigDecimal actualOutlay;
 
	@Column(name = "expected_date")
	private LocalDate expectedDate;
 
	@Column(name = "action_plan", length = 500)
	private String actionPlan;
 
	@Column(name = "pdc_impact", length = 1)
	private String pdcImpact;
 
	@Column(name = "delay_months")
	private Integer delayMonths;

}
