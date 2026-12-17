<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%
	// include with <jsp:param name="projectId" value="..."/>
	String ehProjectParam = request.getParameter("projectId");
	boolean ehHasProject = ehProjectParam != null && ehProjectParam.trim().matches("\\d+");
	String ehProjectId = ehHasProject ? ehProjectParam.trim() : "0";
%>
<style>
	.eh-box { margin-top: 20px; max-width: 1100px; }
	.eh-scroll { width: 100%; overflow-x: auto; }
	.eh-table { width: 100%; min-width: 750px; border-collapse: collapse; }
	.eh-table th, .eh-table td { border: 1px solid #000; padding: 4px 8px; vertical-align: middle; }
	.eh-table th { text-align: center; }
	.eh-table td.eh-amount { text-align: right; }
	.eh-table td.eh-minor { white-space: pre-line; }
	.eh-msg { text-align: center; }
</style>

<div class="eh-box" id="ehBox_<%=ehProjectId%>">
	<div class="eh-scroll">
		<table class="eh-table">
			<thead>
				<tr>
					<th rowspan="2">Minor Head</th>
					<th rowspan="2">Major Head 4076 ? Capital<br>Sub Major Head ? 05 / Heads of Expenditure</th>
					<th colspan="2">Sanctioned</th>
					<th colspan="2">Expenditure</th>
					<th colspan="2">Commitment</th>
					<th colspan="2">In-Pipeline</th>
					<th colspan="2">Balance</th>
				</tr>
				<tr>
					<th>RE</th><th>FE</th>
					<th>RE</th><th>FE</th>
					<th>RE</th><th>FE</th>
					<th>RE</th><th>FE</th>
					<th>RE</th><th>FE</th>
				</tr>
			</thead>
			<tbody>
				<tr><td colspan="12" class="eh-msg"><%= ehHasProject ? "Loading..." : "Project not specified" %></td></tr>
			</tbody>
		</table>
	</div>
</div>

<% if (ehHasProject) { %>
<script>
(function () {
	var projectId = '<%=ehProjectId%>';
	var box  = document.getElementById('ehBox_' + projectId);
	var body = box.querySelector('tbody');
	var FIELDS = [
		'sanctionedRe','sanctionedFe',
		'expenditureRe','expenditureFe',
		'commitmentRe','commitmentFe',
		'inPipelineRe','inPipelineFe',
		'balanceRe','balanceFe'
	];

	function addCell(tr, text, className) {
		var td = document.createElement('td');
		td.textContent = text;          // textContent keeps data text safe
		if (className) td.className = className;
		tr.appendChild(td);
		return td;
	}

	function message(text) {
		body.textContent = '';
		var tr = document.createElement('tr');
		var td = addCell(tr, text, 'eh-msg');
		td.colSpan = 12;
		body.appendChild(tr);
	}

	function draw(rows, uploaded) {
		if (!rows || rows.length === 0) { message('No data found'); return; }
		body.textContent = '';
		var totals = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];   // added in paise to avoid decimal errors
		var minorCell = null, lastMinor = null;

		rows.forEach(function (row) {
			var tr = document.createElement('tr');
			if (row.minorHead !== lastMinor) {
				minorCell = addCell(tr, row.minorHead, 'eh-minor');
				lastMinor = row.minorHead;
			} else {
				minorCell.rowSpan += 1;
			}
			addCell(tr, row.headName);
			FIELDS.forEach(function (field, i) {
				var value = row[field];
				if (value !== null && value !== undefined) totals[i] += Math.round(Number(value) * 100);
				addCell(tr, (value === null || value === undefined) ? '' : Number(value).toFixed(2), 'eh-amount');
			});
			body.appendChild(tr);
		});

		// TOTAL row (RE and FE separately)
		var tr = document.createElement('tr');
		var label = addCell(tr, 'TOTAL', 'eh-amount');
		label.colSpan = 2;
		label.style.fontWeight = 'bold';
		totals.forEach(function (t) {
			addCell(tr, uploaded ? (t / 100).toFixed(2) : '', 'eh-amount').style.fontWeight = 'bold';
		});
		body.appendChild(tr);

		// Last row: TOTAL (RE + FE) combined, one value per group spanning its RE and FE columns
		var tr2 = document.createElement('tr');
		var label2 = addCell(tr2, 'TOTAL (RE + FE)', 'eh-amount');
		label2.colSpan = 2;
		label2.style.fontWeight = 'bold';
		for (var g = 0; g < totals.length; g += 2) {
			var combined = totals[g] + totals[g + 1];
			var td = addCell(tr2, uploaded ? (combined / 100).toFixed(2) : '', 'eh-amount');
			td.colSpan = 2;
			td.style.fontWeight = 'bold';
		}
		body.appendChild(tr2);
	}

	fetch('ExpenditureHeadList.htm?projectId=' + projectId)
		.then(function (r) { return r.json(); })
		.then(function (res) {
			if (!res.success) { message(res.message || 'Could not load data'); return; }
			draw(res.rows, res.uploaded);
		})
		.catch(function () { message('Error while loading'); });
})();
</script>
<% } %>