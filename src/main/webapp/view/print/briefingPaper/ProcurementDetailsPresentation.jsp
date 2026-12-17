<%@page import="com.vts.pfms.master.dto.ProjectFinancialDetails"%>
<%@page import="com.vts.pfms.model.TotalDemand"%>
<%@page import="java.util.stream.Collectors"%>
<%@page import="java.text.Format"%>
<%@page import="com.vts.pfms.NFormatConvertion"%>
<%@page import="java.util.Locale"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.vts.pfms.FormatConverter"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="com.vts.pfms.model.LabMaster"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="com.vts.pfms.committee.model.Committee"%>
<%@page import="java.util.List"%>
<%

DecimalFormat df = new DecimalFormat("####################.##");
FormatConverter fc = new FormatConverter();
SimpleDateFormat sdf = fc.getRegularDateFormat();
SimpleDateFormat sdf1 = fc.getSqlDateFormat();
SimpleDateFormat inputFormat = new SimpleDateFormat("ddMMMyyyy",Locale.ENGLISH);
SimpleDateFormat outputFormat = new SimpleDateFormat("yyyy-MM-dd");	
NFormatConvertion nfc = new NFormatConvertion();
Format format = com.ibm.icu.text.NumberFormat.getCurrencyInstance(new Locale("en", "in"));

List<String> projectidlist = (List<String>) request.getAttribute("projectidlist");
List<Object[]> ProjectDetail = (List<Object[]>) request.getAttribute("ProjectDetails");
List<Object[]> projectdatadetails = (List<Object[]>) request.getAttribute("projectdatadetails");

String Drdologo = (String)request.getAttribute("Drdologo");
String pdc="";String mainpdc="";
long ProjectCost = (long) request.getAttribute("ProjectCost");
String levelid = (String) request.getAttribute("levelid");
Committee committeeData = (Committee) request.getAttribute("committeeData");
String CommitteeCode = committeeData.getCommitteeShortName().trim();
List<Object[]> projectattributeslist = (List<Object[]>) request.getAttribute("projectattributes");
Object[] committeeMetingsCount =  (Object[]) request.getAttribute("committeeMetingsCount");

Map<Integer,String> committeeWiseMap=(Map<Integer,String>)request.getAttribute("committeeWiseMap");
//Map<Integer,String> mapEB=(Map<Integer,String>)request.getAttribute("mapEB");


if(projectattributeslist == null){
	projectattributeslist = new ArrayList<>();
}
String ProjectCode="";
	for(int i=0;i<projectattributeslist.size();i++){
		ProjectCode = ProjectCode +projectattributeslist.get(i)[0].toString()  ;
		if(i!=projectattributeslist.size()-1)ProjectCode=ProjectCode+"/";
	}

String MeetingNo = CommitteeCode+" #"+(Long.parseLong(committeeMetingsCount[1].toString())+1);
LabMaster labInfo=(LabMaster)request.getAttribute("labInfo");
String lablogo = (String)request.getAttribute("lablogo");

String labCode = (String) session.getAttribute("labcode");

List<List<Object[]>> procurementOnDemand = (List<List<Object[]>>) request.getAttribute("procurementOnDemandlist");
List<List<Object[]>> procurementOnSanction = (List<List<Object[]>>) request.getAttribute("procurementOnSanctionlist");

List<Object[]> envisagedDemandlist = (List<Object[]>)request.getAttribute("envisagedDemandlist");
List<TotalDemand> totalprocurementdetails = (List<TotalDemand>) request.getAttribute("TotalProcurementDetails");
List<Object[]> pftsStatusList = (List<Object[]>) request.getAttribute("pftsStatusList");
if(pftsStatusList != null && !pftsStatusList.isEmpty()){
	pftsStatusList.add(0, new Object[]{"0","","Demand to be Initiated."});
}

List<List<Object[]>> overallfinance = (List<List<Object[]>>)request.getAttribute("overallfinance");//b
String IsIbasConnected=(String)request.getAttribute("IsIbasConnected");
List<List<ProjectFinancialDetails>> projectFinancialDetails =(List<List<ProjectFinancialDetails>>)request.getAttribute("financialDetails");

List<List<Object[]>> procurementDetails = (List<List<Object[]>>) request.getAttribute("procurementDetails");

%>


			<!-- ---------------------------------------- P-8a  Details of Procurement Plan Div ----------------------------------------------------- -->
<%
if(!"DLRL".equalsIgnoreCase(labCode)){
int chapter=1;int chapter2=1;
for (int z = 0; z < projectidlist.size(); z++){  %>
			<div class="carousel-item ">

					<div class="content-header row ">
					<div class="col-md-1" ><img class="bp-18"   <%if(Drdologo!=null ){ %> src="data:image/*;base64,<%=Drdologo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> ></div>
					<div class="col-md-1 bp-19" align="left"  ><b class="bp-20"><%=ProjectCode %></b>
					<h6 class="bp-21"><%=pdc %></h6>
					</div>
					<div class="col-md-8">
						<h3>8 (a<%if(projectidlist.size()>1) {%><%="."+chapter++%><%} %>) Details of Procurement Plan (Major Items) (<%=ProjectDetail.get(z)[1]%>)</h3>
					</div>
					<div class="col-md-1 bp-22" align="right"  ><b class="bp-20"><%=MeetingNo %></b></div>
					<div class="col-md-1"><img class="bp-18"   <%if(lablogo!=null ){ %> src="data:image/*;base64,<%=lablogo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> >
					</div>
					</div>
				<div class="content">
					
					<% if (ProjectDetail.size() > 1) { %>
					<div>
						<b>Project : <%=ProjectDetail.get(z)[1]%> <% if (z != 0) {  %>(SUB)<% }  %> </b>
					</div>
					<% } %>
					
									<table class="subtables bp-62"  >
										<thead>
										<tr>
											<th colspan="11" class="text-center"> <span class="currency" >(In &#8377; Lakhs)</span></th>
										</tr>
										 <tr>
										 	<th colspan="11" class="std">Demand Details ( > &#8377; <% if (projectdatadetails.get(0) != null && projectdatadetails.get(0)[13] != null) { %>
													<%=projectdatadetails.get(0)[13].toString().replaceAll("\\.\\d+$", "")%> ) <% } else { %> - )<% } %>
												
											</th>
										</tr>
										</thead>
										
										<tr>
											<th class="std bp-63" >SN</th>
											<th class="std bp-64" >Demand No<br>Demand Date</th>
<!-- 											<th class="std" style="border: 1px solid black;max-width:90px; ">Demand Date</th>
 -->											<th class="std bp-65" colspan="4" > Nomenclature</th>
										 	<th class="std bp-64" > Est. Cost</th>
											<th class="std bp-64" > Status</th>
											<th class="std bp-65" colspan="3">Remarks</th>
										</tr>
										    <% int k=0;
										    if(procurementOnDemand.get(z)!=null &&  procurementOnDemand.get(z).size()>0){
										    Double estcost=0.0;
										    Double socost=0.0;
										    for(Object[] obj : procurementOnDemand.get(z)){ 
										    	k++; %>
											<tr>
												<td class="std border border-dark"  ><%=k%></td>
												<td class="std border border-dark"  ><%=obj[1]%><br><%=sdf.format(sdf1.parse(obj[3].toString()))%></td>
<%-- 												<td class="std"  style=" border: 1px solid black;"><%=sdf.format(sdf1.parse(obj[3].toString()))%></td>
 --%>												<td class="std" colspan="4" ><%=obj[8]%></td>
												<td class="std text-right"> <%=format.format(new BigDecimal(obj[5].toString())).substring(1)%></td>
												<td class="std border border-dark"  > <%=obj[10]%> </td>
												<td class="std border border-dark" colspan="3" ><%=obj[11]%> </td>		
											</tr>		
											<%
											estcost += Double.parseDouble(obj[5].toString());
										    }%>
										    
										    <tr>
										    	<td class="std" colspan="8" ><b>Total</b></td>
										    	<td class="std text-center" ><b><%=df.format(estcost)%></b></td>
										    	
										    	<td class="std text-right" colspan="2"></td>

										    </tr>
										    
										    
										    <% }else{%>											
												<tr><td colspan="11"  class="std border border-dark text-center"  >Nil </td></tr>
											<%} %>
											<!-- ********************************Future Demand Start *********************************** -->
											<tr>
											<th class="std" colspan="11" class="border border-dark"><span class="mainsubtitle">Future Demand</span></th>
											</tr>
											<tr>
												 <th class="std border border-dark width15" >SN</th>
													 <th class="std border border-dark width295"  colspan="4" > Nomenclature</th>
													 <th class="std  border border-dark width80" > Est. Cost-Lakh &#8377;</th>
													 <th class="std border border-dark widthM50" > Status</th>
													 <th class="std border border-dark widthM310" colspan="4" >Remarks</th>
											</tr>
										
										    			    <% int a=0;
										    if(envisagedDemandlist!=null &&  envisagedDemandlist.size()>0){
										    Double estcost=0.0;
										    Double socost=0.0;
										    for(Object[] obj : envisagedDemandlist){ 
										    	a++; %>
											<tr>
												<td class="std border border-dark"  ><%=a%></td>
												<td class="std border border-dark" colspan="4"  ><%=obj[3]%></td>
												<td class="std border border-dark text-right"> <%=format.format(new BigDecimal(obj[2].toString())).substring(1)%></td>
												<td class="std border border-dark"  > <%=obj[6]%> </td>
												<td class="std border border-dark" colspan="4"><%=obj[4]%> </td>		
											</tr>		
											<%
												estcost += Double.parseDouble(obj[2].toString());
										    }%>
										    
										    <tr>
										    	<td  class="std border border-dark text-right"colspan="7" ><b>Total</b></td>
										    	<td class="std border border-dark text-right"  colspan="4"><b><%=df.format(estcost)%></b></td>
										    </tr>
										    
										    
										    <% }else{%>											
												<tr><td colspan="11" class="std border border-dark text-right" >Nil </td></tr>
											<%} %>
											
									<!-- ********************************Future Demand End *********************************** -->
											
											 <tr >
											 
												<th  class="std"  colspan="11">Orders Placed ( > &#8377; <% if (projectdatadetails.get(0) != null && projectdatadetails.get(0)[13] != null) { %>
													<%=projectdatadetails.get(0)[13].toString().replaceAll("\\.\\d+$", "")%> ) <% } else { %> - )<% } %>
												</th>
											 </tr>
										
										  	 <tr>	
										  	 	 <th class="std border border-dark width30" rowspan="1">SN</th>
										  	 	 <th class="std border border-dark width150" >Demand No <br>Demand  Date</th>
										  	 	<!--  <th class="std" style="border: 1px solid black;" >Demand  Date</th> -->
												 <th class="std border border-dark" colspan="2" > Nomenclature</th>
												 <th class="std border border-dark width150"  >Supply Order No <br> SO Date </th>
												 <th class="std width100 border border-dark"  colspan="1" >SO Cost-Lakh &#8377;</th>
												<!--  <th class="std" style="border: 1px solid black;max-width:90px;	">DP Date</th> -->
													 <th class="std width100 border border-dark" >DP Date<br> Rev DP</th>
												 <th class="std  width200 border border-dark" colspan="2" >Vendor Name</th>
												 <th class="std width80 border border-dark" > Status</th>
												<th class="std width200 border border-dark "> Remarks</th>
												</tr>
											
											
											<%if(procurementOnSanction.get(z)!=null && procurementOnSanction.get(z).size()>0){ 
												  int rowk=0;
										    	  Double estcost=0.0;
												  Double socost=0.0;
												  String demand="";
												  List<Object[]> list = new ArrayList<>();
												  for(Object[] obj:procurementOnSanction.get(z)){ 
													if(obj[2]!=null){
														if(!obj[1].toString().equalsIgnoreCase(demand)){
															rowk++;
											  	 		 	 list = procurementOnSanction.get(z).stream().filter(e-> e[0].toString().equalsIgnoreCase(obj[0].toString())).collect(Collectors.toList());
														}
													}
													  
											%>
					<tr>
					<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>  class="bp-66"<%} else{ %> class="bp-67"<%} %>>
					<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=rowk %>
					<%} %>
					</td>
					<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> class="bp-66"<%} else{ %> class="bp-67"<%} %>>
					<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %><%if(obj[1]!=null) {%> <%=obj[1].toString()%><% }else{ %>-<%} %><br>
					<%=sdf.format(sdf1.parse(obj[3].toString()))%>
					<%} %>
					</td>
					<td colspan="2" <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> class="bp-66"<%} else{ %> class="bp-67"<%} %>>
					<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=obj[8]%>
					<%} %>
					</td>
				<td class="border border-dark text-center">
				<% if(obj[2]!=null){%> <%=(obj[2].toString())%> <%}else{ %>-<%} %><br>
					<%if(obj[16]!=null){%> <%=sdf.format(sdf1.parse(obj[16].toString()))%> <%}else{ %> - <%} %>
				</td>
				<td class="border border-dark text-right"><%if(obj[6]!=null){%> <%=format.format(new BigDecimal(obj[6].toString())).substring(1)%> <%} else{ %> - <%} %></td>
				<td class="border border-dark">
				<%if(obj[4]!=null){%> <%=sdf.format(sdf1.parse(obj[4].toString()))%> <%}else{ %> - <%} %><br>
				<span class="text-center"><%if(obj[7]!=null){if(!obj[7].toString().equals("null")){%> <%=sdf.format(sdf1.parse(obj[7].toString()))%><%}}else{ %>-<%} %></span>	</td>
					<td colspan="2" class="border border-dark"><%=obj[12] %> </td>
					<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>class="bp-66"<%} else{ %> class="bp-67"<%} %>>
						<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=obj[10]%>
					<%} %>
					
					</td>					
					<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> class="bp-66"<%} else{ %> class="bp-67"<%} %>>
						<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=(obj[11].toString())%>
					<%} %>
					</td>
					</tr>
											<%
											demand = obj[1].toString();
											Double value = 0.00;
								  	 		if(obj[6]!=null){
								  	 			value=Double.parseDouble(obj[6].toString());
								  	 		}
								  	 		
								  	 		estcost += Double.parseDouble(obj[5].toString());
								  	 		socost +=  value;
											}
											%>
											
												<tr>
										    	<td colspan="5" class="std border border-dark text-right" ><b>Total</b></td>
										    	<td colspan="1" class="std border border-dark text-right" ><b><%=df.format(socost)%></b></td>
										    	<td colspan="5" class="std border border-dark text-right" ></td>
										   		 </tr>	
										 <% }else{%>
											
												<tr><td colspan="8"  class="std border border-dark text-right text-center">Nil </td></tr>
											<%} %>
									</table> 
					<table class="subtables bp-55 mb-1" >
						<thead>
							<tr>
								<th colspan="5" class="text-right border-0"><span class="currency">(In &#8377; Lakhs)</span></th>
							</tr>
							<tr>
								<th colspan="5"><span class="mainsubtitle">Total Summary of Procurement</span></th>
							</tr>
						</thead>

						<tbody>
							<tr>
								<th>No. of Demand</th>
								<th>Est. Cost</th>
								<th>No. of Orders</th>
								<th>SO Cost</th>
								<th>Expenditure</th>
							</tr>

							<% if (totalprocurementdetails != null && totalprocurementdetails.size() > 0) {
								for (TotalDemand obj : totalprocurementdetails) {
									if (obj.getProjectCode().equalsIgnoreCase(String.valueOf(ProjectDetail.get(z)[1]))) { %>
							<tr>
								<td class="text-center"><%=obj.getDemandCount()%></td>
								<td class="text-center"><%=obj.getEstimatedCost()%></td>
								<td class="text-center"><%=obj.getSupplyOrderCount()%></td>
								<td class="text-center"><%=obj.getTotalOrderCost()%></td>
								<td class="text-center"><%=obj.getTotalExpenditure()%></td>
							</tr>
							<% } } } else { %>
							<tr>
								<td class="std text-center" colspan="5" >IBAS
									Server Could Not Be Connected</td>
							</tr>
							<% } %>
						</tbody>
					</table>
			
				
				</div>

			</div>


			<!-- ----------------------------------------  Details of Procurement Plan Div ----------------------------------------------------- -->
			
			<!-- ---------------------------------------- P-8b  Procurement status Report Div ----------------------------------------------------- -->

 <%--for (int z = 0; z < projectidlist.size(); z++) { %> --%>
			<div class="carousel-item ">

	
				
					<div class="content-header row ">
					<div class="col-md-1" ><img class="bp-18"   <%if(Drdologo!=null ){ %> src="data:image/*;base64,<%=Drdologo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> ></div>
					<div class="col-md-1 bp-19" align="left"  ><b class="bp-20"><%=ProjectCode %></b>
					<h6 class="bp-21"><%=pdc %></h6>
					</div>
					<div class="col-md-8">
						<h3>8 (b<%if(projectidlist.size()>1) {%><%="."+(chapter2++)%><%} %>) Procurement Status <%if(projectidlist.size()>1) {%> (<%=ProjectDetail.get(z)[1]%> ) <%} %></h3>
					</div>
					<div class="col-md-1 bp-22" align="right"  ><b class="bp-20"><%=MeetingNo %></b></div>
					<div class="col-md-1"><img class="bp-18"   <%if(lablogo!=null ){ %> src="data:image/*;base64,<%=lablogo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> >
					</div>
					</div>

				<div class="content">
					
					<%
					if (ProjectDetail.size() > 1) {
					%>
					<div>
						<b>Project : <%=ProjectDetail.get(z)[1]%> <% if (z != 0) {  %>(SUB)<% }  %> </b>
					</div>
					<% } %>

			
							 		<table  class="bp-68" >
									<thead>
										<tr>
											<th colspan="29" class="text-right border-0"><span class="currency">(In &#8377; Lakhs)</span></th>
										</tr>
										<tr>
											<th colspan="29" ><span class="mainsubtitle">Procurement Status</span></th>
									 	</tr>
									 	<tr>
											<th class="width40">SN</th>
											<th class="width280">Item Name</th>
											<th class="width155">Est/SO Cost <br><span class="currency font-weight-bold"  >(In &#8377; Lakhs)</span></th>
										<%for(int i=0;i<=pftsStatusList.size();i++) {%>
										<th class="width35"><%=i %></th>
										<%} %>
									 	</tr>
									</thead>
									<tbody>
								    <%	List<Object[]> procuremntsList = new ArrayList<>();
											if( procurementOnDemand.get(z)!=null ){  procuremntsList.addAll(procurementOnDemand.get(z)); }
											if( procurementOnSanction.get(z)!=null ){  procuremntsList.addAll(procurementOnSanction.get(z)); }
									%>
									     <%int psn=0; for(Object[] proc : procuremntsList){psn++; %>
											  <tr>
												<td class="text-center"><%=psn %></td>
												<td>
													<%if(proc[8].toString().length()>60){ %>
													<%=(proc[8].toString().substring(0,60)) %> ...
													<%}else{ %>
													<%=(proc[8].toString() )%>
													<%} %>
												</td>
												<td class="text-right">
													<%if(proc[9].toString().equalsIgnoreCase("S")){ %>
														<%=proc[6] %>
													<%}else{ %>
														<%=proc[5] %>
													<%} %>
												</td>
												<td class="bg-success"></td>
												<% int filestatus = Integer.parseInt(proc[13].toString());
													int tempstatus = filestatus;
												%>
												<%
												int tdc = 1;
												for(Object obj : pftsStatusList){ %>
												
													<%if(filestatus>11){  filestatus--;  } %>
													<%if(filestatus>25){  filestatus--;  } %>
													
													
													<%if(tdc < (tempstatus)){ %>
														<td class="bg-success"></td>
													<%}else if(tdc == (tempstatus)){ %>
														<td class="bg-success text-light">*</td>
													<%}else if(tdc >(tempstatus)){ %>
														<td ></td>
													<%} %>
													
												<%tdc++; } %>
											</tr>
									<%}if(envisagedDemandlist!=null && envisagedDemandlist.size()>0){
										for(Object[] envi : envisagedDemandlist){psn++; %>
										<tr>
												<td class="text-center"><%=psn %></td>
												<td><%=envi[3] %></td>
												<td class="text-right"><%=envi[2] %></td>
												<td class="bp-69">*</td>
												<%for(int index = 0; index < pftsStatusList.size(); index++){ %>
												<td></td>
												<%} %>
												</tr>
										<%}} %>

										
										<%if(psn ==0 && envisagedDemandlist.size()==0 ){ %>
											<tr>
										      <td colspan="<%= pftsStatusList.size() + 4%>" class="text-center">Nil</td>
										   </tr>
										<%} %>
										
								 	</tbody>
								</table>
								<table class="subtables bp-70">
								
								<%
								    if (pftsStatusList != null && !pftsStatusList.isEmpty()) {
								    	pftsStatusList.add(0, new Object[]{"0","","Demand to be Initiated."});
								        int total = pftsStatusList.size();
								        int rowsPerColumn = (int) Math.ceil((double) total / 4);
								
								        int totalColumns = (int) Math.ceil((double) total / rowsPerColumn);
								
								        for (int row = 0; row < rowsPerColumn; row++) {
								%>
								            <tr>
								<%
								            for (int col = 0; col < totalColumns; col++) {
								
								                int index = col * rowsPerColumn + row;
								
								                if (index < total) {
								
								                    Object[] status = pftsStatusList.get(index);
								%>
								                    <td><%= status[0] %></td>
								                    <td><%= status[2] %></td>
								<%
								                } else {
								%>
								                    <td></td>
								                    <td></td>
								<%
								                }
								            }
								%>
								            </tr>
								<%
								        }
								    }
								%>
								
								</table>
								<!-- <table class="subtables bp-70"  >
								    <tr>
										<td>0</td>
										<td>Demand to be Initiated</td>
										<td>7</td>
										<td>TCEC Approved</td>
										<td>14</td>
										<td>CDR</td>
										<td>21</td>
										<td>Inward Inspection Clearance</td>
									</tr>
									<tr>
							            <td>1</td>
										<td>Demand Initiated</td>
										<td>8</td>
										<td>TPC Approved</td>
										<td>15</td>
										<td>Acceptance of Critical BoM by Dev Partner</td>
										<td>22</td>
										<td>Payment Process</td>
									</tr>
									<tr>
										<td>2</td>
										<td>SPC Cleared</td>
									    <td>9</td>
										<td>Financial Sanction</td>
										<td>16</td>
										<td>Realization Completed</td>
										<td>23</td>
										<td>Partially Paid</td>
									</tr>
									<tr>
										<td>3</td>
										<td>Demand Approved</td>
									    <td>10</td>
										<td>Order Placement</td>
										<td>17</td>
										<td>FAT Completed</td>
										<td>24</td>
										<td>Payment Released</td>
									</tr>
									<tr>
										<td>4</td>
										<td>Tender Enquiry Floated</td>
										<td>11</td>
										<td>PDR</td>
										<td>18</td>
										<td>ATP/QTP Completed</td>
										<td>25</td>
										<td>Available for Integration</td>
									</tr>
									<tr>
										<td>5</td>
										<td>Receipt of Quotations</td>
										<td>12</td>
										<td>SO for Critical BoM by Dev Partner</td>
										<td>19</td>
										<td>Delivery at Stores</td>
										<td></td>
										<td></td>
									</tr>
									<tr>
										<td>6</td>
										<td>Tender Opening</td>
										<td>13</td>
										<td>DDR</td>
										<td>20	</td>
										<td>SAT / SoFT</td>
										<td></td>
										<td></td>
									</tr>
								</table> -->
					</div>
				</div>
				<!-- ---------------------------------------- Procurement status Report Div ----------------------------------------------------- -->
			   <%
				}
 			}else{
 				int chapter=1;int chapter2=1;char fch='a'; 
 			for (int z = 0; z < projectidlist.size(); z++){ %>
			<div class="carousel-item ">

					<div class="content-header row ">
					<div class="col-md-1" ><img class="bp-18"   <%if(Drdologo!=null ){ %> src="data:image/*;base64,<%=Drdologo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> ></div>
					<div class="col-md-1 bp-19" align="left"  ><b class="bp-20"><%=ProjectCode %></b>
					<h6 class="bp-21"><%=pdc %></h6>
					</div>
					<div class="col-md-8">
					<h3>8 (a<%if(projectidlist.size()>1) {%><%="."+chapter++%><%} %>) Details of Procurement Plan (Major Items) (<%=ProjectDetail.get(z)[1]%>)</h3>
					</div>
					<div class="col-md-1 bp-22" align="right"  ><b class="bp-20"><%=MeetingNo %></b></div>
					<div class="col-md-1"><img class="bp-18"   <%if(lablogo!=null ){ %> src="data:image/*;base64,<%=lablogo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> >
					</div>
					</div>
				<div class="content">
					<% if (ProjectDetail.size() > 1) { %>
					<div>
						<b>Project : <%=ProjectDetail.get(z)[1]%> <% if (z != 0) {  %>(SUB)<% }  %> </b>
					</div>
					<% } %>

					<br>
					<table class="subtables" >
						<thead>
							<tr>
								<th>S.No </th>
								<th>Name of item</th>
								<th>Cost</th>
								<th>Type of Tender </th>
								<th>Demand Initiation date</th>
								<th>Approval date </th>
								<th>RFP floated on </th>
								<th>TEC conducted </th>
								<th>TPC conducted </th>
								<th>Supply order placed </th>
								<th>Delivery/Inspection (ATP) </th>
								<th>Current status / Remarks </th>
							</tr>
						</thead>
						<tbody>
							<%if(procurementDetails != null && !procurementDetails.isEmpty()) {
								List<Object[]> list = procurementDetails.get(z);
								if(list != null && !list.isEmpty()){
								int sn = 1;
								for(Object[] obj: list){
							%>
							<tr>
								<td class="text-center"><%=sn++ %></td>
								<td class="text-left"><%=obj[3] != null ? obj[3].toString() : " - " %></td>
								<td class="text-right"><%=obj[2] != null ? obj[2].toString() : " - " %></td>
								<td class="text-center"><%=obj[12] != null ? obj[12].toString() : " - " %></td>
								<td class="text-center"><%=obj[1] != null ? sdf.format(sdf1.parse(obj[1].toString())) : " - " %></td>
								<td class="text-center"><%=obj[4] != null ? sdf.format(sdf1.parse(obj[4].toString())) : " - " %></td>
								<td class="text-center"><%=obj[13] != null ? sdf.format(sdf1.parse(obj[13].toString())) : " - " %></td>
								<td class="text-center"><%=obj[5] != null ? sdf.format(sdf1.parse(obj[5].toString())) : " - " %></td>
								<td class="text-center"><%=obj[6] != null ? sdf.format(sdf1.parse(obj[6].toString())) : " - " %></td>
								<td class="text-center"><%=obj[7] != null ? sdf.format(sdf1.parse(obj[7].toString())) : " - " %></td>
								<td class="text-center"><%=obj[9] != null ? sdf.format(sdf1.parse(obj[9].toString())) : " - " %></td>
								<td class="text-center"><%=obj[11] != null ? obj[11].toString() : " - " %></td>
							</tr>
							<%}
							}}else{ %>
							<tr>
								<td colspan="12" class="text-center bp-72">No Records Available</td>
							</tr>
							<%} %>							
						</tbody>
					</table>
				  </div>
				</div>
				
				<div class="carousel-item ">

	
				
					<div class="content-header row ">
					<div class="col-md-1" ><img class="bp-18"   <%if(Drdologo!=null ){ %> src="data:image/*;base64,<%=Drdologo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> ></div>
					<div class="col-md-1 bp-19" align="left"  ><b class="bp-20"><%=ProjectCode %></b>
					<h6 class="bp-21"><%=pdc %></h6>
					</div>
					<div class="col-md-8">
						<h3>8 (b<%if(projectidlist.size()>1) {%><%="."+(chapter2++)%><%} %>) Procurement Status <%if(projectidlist.size()>1) {%> (<%=ProjectDetail.get(z)[1]%> ) <%} %></h3>
					</div>
					<div class="col-md-1 bp-22" align="right"  ><b class="bp-20"><%=MeetingNo %></b></div>
					<div class="col-md-1"><img class="bp-18"   <%if(lablogo!=null ){ %> src="data:image/*;base64,<%=lablogo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> >
					</div>
					</div>

				<div class="content">
					
					<%
					if (ProjectDetail.size() > 1) {
					%>
					<div>
						<b>Project : <%=ProjectDetail.get(z)[1]%> <% if (z != 0) {  %>(SUB)<% }  %> </b>
					</div>
					<% } %>

			
							 		<table  class="bp-68" >
									<thead>
										<tr>
											<th colspan="29" class="text-right border-0"><span class="currency">(In &#8377; Lakhs)</span></th>
										</tr>
										<tr>
											<th colspan="29" ><span class="mainsubtitle">Procurement Status</span></th>
									 	</tr>
									 	<tr>
											<th class="width40">SN</th>
											<th class="width280">Item Name</th>
											<th class="width155">Est/SO Cost <br><span class="currency font-weight-bold"  >(In &#8377; Lakhs)</span></th>
										<%for(int i=0;i<=pftsStatusList.size();i++) {%>
										<th class="width35"><%=i %></th>
										<%} %>
									 	</tr>
									</thead>
									<tbody>
								    <%	List<Object[]> procuremntsList = new ArrayList<>();
											if( procurementOnDemand.get(z)!=null ){  procuremntsList.addAll(procurementOnDemand.get(z)); }
											if( procurementOnSanction.get(z)!=null ){  procuremntsList.addAll(procurementOnSanction.get(z)); }
									%>
									     <%int psn=0; for(Object[] proc : procuremntsList){psn++; %>
											  <tr>
												<td class="text-center"><%=psn %></td>
												<td>
													<%if(proc[8].toString().length()>60){ %>
													<%=(proc[8].toString().substring(0,60)) %> ...
													<%}else{ %>
													<%=(proc[8].toString() )%>
													<%} %>
												</td>
												<td class="text-right">
													<%if(proc[9].toString().equalsIgnoreCase("S")){ %>
														<%=proc[6] %>
													<%}else{ %>
														<%=proc[5] %>
													<%} %>
												</td>
												<td class="bg-success"></td>
												<% int filestatus = Integer.parseInt(proc[13].toString());
													int tempstatus = filestatus;
												%>
												<%
												int tdc = 1;
												for(Object obj : pftsStatusList){ %>
												
													<%if(filestatus>11){  filestatus--;  } %>
													<%if(filestatus>25){  filestatus--;  } %>
													
													
													<%if(tdc < (tempstatus)){ %>
														<td class="bg-success"></td>
													<%}else if(tdc == (tempstatus)){ %>
														<td class="bg-success text-light">*</td>
													<%}else if(tdc >(tempstatus)){ %>
														<td ></td>
													<%} %>
													
												<%tdc++; } %>
											</tr>
									<%}if(envisagedDemandlist!=null && envisagedDemandlist.size()>0){
										for(Object[] envi : envisagedDemandlist){psn++; %>
										<tr>
												<td class="text-center"><%=psn %></td>
												<td><%=envi[3] %></td>
												<td class="text-right"><%=envi[2] %></td>
												<td class="bp-69">*</td>
												<%for(int index = 0; index < pftsStatusList.size(); index++){ %>
												<td></td>
												<%} %>
												</tr>
										<%}} %>

										
										<%if(psn ==0 && envisagedDemandlist.size()==0 ){ %>
											<tr>
										      <td colspan="<%= pftsStatusList.size() + 4%>" class="text-center">Nil</td>
										   </tr>
										<%} %>
										
								 	</tbody>
								</table>
								<table class="subtables bp-70">
								
								<%
								    if (pftsStatusList != null && !pftsStatusList.isEmpty()) {
								        int total = pftsStatusList.size();
								        int rowsPerColumn = (int) Math.ceil((double) total / 4);
								
								        int totalColumns = (int) Math.ceil((double) total / rowsPerColumn);
								
								        for (int row = 0; row < rowsPerColumn; row++) {
								%>
								            <tr>
								<%
								            for (int col = 0; col < totalColumns; col++) {
								
								                int index = col * rowsPerColumn + row;
								
								                if (index < total) {
								
								                    Object[] status = pftsStatusList.get(index);
								%>
								                    <td><%= status[0] %></td>
								                    <td><%= status[2] %></td>
								<%
								                } else {
								%>
								                    <td></td>
								                    <td></td>
								<%
								                }
								            }
								%>
								            </tr>
								<%
								        }
								    }
								%>
								
								</table>
					</div>
				</div>			
			<%} }%>
			
			
			
			
			<% char fch='a'; for (int z = 0; z < projectidlist.size(); z++) {%>
			<div class="carousel-item ">

					<div class="content-header row ">
					<div class="col-md-1" ><img class="bp-18"   <%if(Drdologo!=null ){ %> src="data:image/*;base64,<%=Drdologo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> ></div>
					<div class="col-md-1 bp-19" align="left"  ><b class="bp-20"><%=ProjectCode %></b>
					<h6 class="bp-21"><%=pdc %></h6>
					</div>
					<div class="col-md-8">
					<h3>9<%if(projectidlist.size()>1) {%> (<%=(fch++) %>) <%} %>.  Overall Financial Status</h3>
					</div>
					<div class="col-md-1 bp-22" align="right"  ><b class="bp-20"><%=MeetingNo %></b></div>
					<div class="col-md-1"><img class="bp-18"   <%if(lablogo!=null ){ %> src="data:image/*;base64,<%=lablogo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> >
					</div>
					</div>
				<div class="content">
					<%
						double totSanctionCost=0,totReSanctionCost=0,totFESanctionCost=0;
	                	double totExpenditure=0,totREExpenditure=0,totFEExpenditure=0;
	                 	double totCommitment=0,totRECommitment=0,totFECommitment=0,totalDIPL=0,totalREDIPL=0,totalFEDIPL=0;
		                double totBalance=0,totReBalance=0,totFeBalance=0,btotalRe=0,btotalFe=0;
						%>
					<% if (ProjectDetail.size() > 1) { %>
					<div>
						<b>Project : <%=ProjectDetail.get(z)[1]%> <% if (z != 0) {  %>(SUB)<% }  %> </b>
					</div>
					<% } %>

					<br>
					
					<%if("DLRL".equalsIgnoreCase(labCode)){ %>
					
								<%-- TEMP DEBUG: delete this line once the table shows --%>
								<!-- Heads of Expenditure : Excel upload and table -->
								<jsp:include page="../ExpenditureHeadTableOnly.jsp">
										<jsp:param name="projectId" value="<%= String.valueOf(ProjectDetail.get(z)[0]) %>" />
									</jsp:include>
					</div></div><%-- close .content and .carousel-item (the DLRL branch closes them itself) --%>
							<%}else { %>
					<table class="subtables" >
						<thead>
							<tr>
								<td colspan="14" class="text-right border-0"><span
									class="currency"><b>(In &#8377; <%if("DLRL".equalsIgnoreCase(labInfo.getLabCode())){ %>Lakhs<%}else {%>Crore<%} %>)</b></span></td>
							</tr>
							<tr>
								<th colspan="2" class="bp-71">Head </th>
								<th colspan="2" class="bp-72">Sanction </th>
								<th colspan="2" class="bp-72">Expenditure </th>
								<th colspan="2" class="bp-72">Out Commitment </th>
								<th colspan="2" class="bp-72">Balance </th>
								<th colspan="2" class="bp-72">DIPL </th>
								<th colspan="2" class="bp-72">Notional Balance </th>
							</tr>
							<tr>
								<th class="width30 text-center">SN</th>
								<th class="width180" width="10">Head</th>
								<th>RE</th>
								<th>FE</th>
								<th>RE</th>
								<th>FE</th>
								<th>RE</th>
								<th>FE</th>
								<th>RE</th>
								<th>FE</th>
								<th>RE</th>
								<th>FE</th>
								<th>RE</th>
								<th>FE</th>
							</tr>
						</thead>
			          <%if(IsIbasConnected==null || IsIbasConnected.equalsIgnoreCase("Y")) { %>
			                    <tbody>
			                    <% 

				                int count=1;
			                        if(projectFinancialDetails!=null && projectFinancialDetails.size()>0 && projectFinancialDetails.get(z)!=null ){
			                      for(ProjectFinancialDetails projectFinancialDetail:projectFinancialDetails.get(z)){                       %>
			 
			                         <tr>
										<td align="center" class="bp-73"><%=count++ %></td>
										<td ><b><%=projectFinancialDetail.getBudgetHeadDescription()%></b></td>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getReSanction()) %></td>
										<%totReSanctionCost+=(projectFinancialDetail.getReSanction());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getFeSanction())%></td>
										<%totFESanctionCost+=(projectFinancialDetail.getFeSanction());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getReExpenditure()) %></td>
										<%totREExpenditure+=(projectFinancialDetail.getReExpenditure());%>
									    <td align="right" class="text-right"><%=df.format(projectFinancialDetail.getFeExpenditure())%></td>
										<%totFEExpenditure+=(projectFinancialDetail.getFeExpenditure());%>
									    <td align="right" class="text-right"><%=df.format(projectFinancialDetail.getReOutCommitment())%></td>
										<%totRECommitment+=(projectFinancialDetail.getReOutCommitment());%>
									    <td align="right" class="text-right"><%=df.format(projectFinancialDetail.getFeOutCommitment())%></td>
										<%totFECommitment+=(projectFinancialDetail.getFeOutCommitment());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getReBalance()+projectFinancialDetail.getReDipl())%></td>
										<%btotalRe+=(projectFinancialDetail.getReBalance()+projectFinancialDetail.getReDipl());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getFeBalance()+projectFinancialDetail.getFeDipl())%></td>
								       	<%btotalFe+=(projectFinancialDetail.getFeBalance()+projectFinancialDetail.getFeDipl());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getReDipl())%></td>
										<%totalREDIPL+=(projectFinancialDetail.getReDipl());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getFeDipl())%></td>
										<%totalFEDIPL+=(projectFinancialDetail.getFeDipl());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getReBalance())%></td>
										<%totReBalance+=(projectFinancialDetail.getReBalance());%>
										<td align="right" class="text-right"><%=df.format(projectFinancialDetail.getFeBalance())%></td>
										<%totFeBalance+=(projectFinancialDetail.getFeBalance());%>
									</tr>
			<%} }%>

					<tr>
						<td colspan="2"><b>Total</b></td>
						<td align="right" class="text-right"><%=df.format(totReSanctionCost)%></td>
						<td align="right" class="text-right"><%=df.format(totFESanctionCost)%></td>
						<td align="right" class="text-right"><%=df.format(totREExpenditure)%></td>
						<td align="right" class="text-right"><%=df.format(totFEExpenditure)%></td>
						<td align="right" class="text-right"><%=df.format(totRECommitment)%></td>
						<td align="right" class="text-right"><%=df.format(totFECommitment)%></td>
						<td align="right" class="text-right"><%=df.format(btotalRe)%></td>
						<td align="right" class="text-right"><%=df.format(btotalFe)%></td>
						<td align="right" class="text-right"><%=df.format(totalREDIPL)%></td>
						<td align="right" class="text-right"><%=df.format(totalFEDIPL)%></td>
						<td align="right" class="text-right"><%=df.format(totReBalance)%></td>
						<td align="right" class="text-right"><%=df.format(totFeBalance)%></td>
					</tr>
					<tr>
						<td colspan="2"><b>GrandTotal</b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totReSanctionCost+totFESanctionCost)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totREExpenditure+totFEExpenditure)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totRECommitment+totFECommitment)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(btotalRe+btotalFe)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totalREDIPL+totalFEDIPL)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totReBalance+totFeBalance)%></b></td>
					</tr>
			                         
			                         
			                         
			                    
			                 
			     </tbody>
			     <%}else{ %>
			     <tbody id="tbody<%=ProjectDetail.get(z)[0].toString()%>">
			     <%int count=0;
			     if(overallfinance!=null && overallfinance.size()>0 && overallfinance.get(z)!=null && overallfinance.get(z).size()>0)  {
			    	for(Object[]obj:overallfinance.get(z)){ 
			    	 %>
			    	 <tr>
			   <td 	align="center"class="bp-74"><%=++count %></td>
				<td class="text-justify"><b><%=obj[4].toString()%></b></td>
				<td class="text-right"><%=obj[5].toString()%></td>
				<td class="text-right"><%=obj[6].toString()%></td>
				<td class="text-right"><%=obj[7].toString()%></td>
				<td class="text-right"><%=obj[8].toString()%></td>
				<td class="text-right"><%=obj[9].toString()%></td>
				<td class="text-right"><%=obj[10].toString()%></td>
				<td class="text-right"><%=obj[11].toString()%></td>
				<td class="text-right"><%=obj[12].toString()%></td>
				<td class="text-right"><%=obj[13].toString()%></td>
				<td class="text-right"><%=obj[14].toString()%></td>
				<td class="text-right"><%=obj[15].toString()%></td>
				<td class="text-right"><%=obj[16].toString()%></td>
				</tr>
			     <%}%>
			    	 	<tr>
						<td colspan="2"><b>Total</b></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[17].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[18].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[19].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[20].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[21].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[22].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[23].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[24].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[25].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[26].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[27].toString()%></td>
						<td align="right" class="text-right"><%=overallfinance.get(z).get(0)[28].toString()%></td>
					</tr>
			     	<tr>
						<td colspan="2"><b>GrandTotal</b></td>
						<td colspan="2" align="right" class="text-right"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[17].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[18].toString())%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[19].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[20].toString())%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[21].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[22].toString())%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[23].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[24].toString())%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[25].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[26].toString())%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[27].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[28].toString())%></b></td>				     
			     	</tr>
			     <%}else{%> 
			     	<tr>
						<td colspan="2"><b>Total</b></td>
						<td align="right" class="text-right"><%=df.format(totReSanctionCost)%></td>
						<td align="right" class="text-right"><%=df.format(totFESanctionCost)%></td>
						<td align="right" class="text-right"><%=df.format(totREExpenditure)%></td>
						<td align="right" class="text-right"><%=df.format(totFEExpenditure)%></td>
						<td align="right" class="text-right"><%=df.format(totRECommitment)%></td>
						<td align="right" class="text-right"><%=df.format(totFECommitment)%></td>
						<td align="right" class="text-right"><%=df.format(btotalRe)%></td>
						<td align="right" class="text-right"><%=df.format(btotalFe)%></td>
						<td align="right" class="text-right"><%=df.format(totalREDIPL)%></td>
						<td align="right" class="text-right"><%=df.format(totalFEDIPL)%></td>
						<td align="right" class="text-right"><%=df.format(totReBalance)%></td>
						<td align="right" class="text-right"><%=df.format(totFeBalance)%></td>
					</tr>
					<tr>
						<td colspan="2"><b>GrandTotal</b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totReSanctionCost+totFESanctionCost)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totREExpenditure+totFEExpenditure)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totRECommitment+totFECommitment)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(btotalRe+btotalFe)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totalREDIPL+totalFEDIPL)%></b></td>
						<td colspan="2" align="right" class="text-right"><b><%=df.format(totReBalance+totFeBalance)%></b></td>
					</tr>
			     <% }%>
			     </tbody>
			     <% } %>
					</table></div></div>
			<%} } %>
