<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
    <!-- Resource 영역 -->
    <%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
    
    <!-- Page Script 영역 -->
    <script type="text/javascript">
        
    
        //JQuery Ready
        $(document).ready(function() {
            //console.log("JQuery Ready!");   
            
            $("#s_rpt_ym").val("${rmap.param.s_rpt_ym}");
        	$("#s_rpt_trty_dscd").val("${rmap.param.s_rpt_trty_dscd}");
        	
        	if("${rmap.param.s_input_dscd}" == ""){
        		$("#s_input_dscd").val("I");
        	}else{
        		$("#s_input_dscd").val("${rmap.param.s_input_dscd}");	
        	}
        	
        	
        });
    
    
        function whenSubmit(proc) {
        	if($.trim($("#s_rpt_ym").val()) == ""){
                alert("보고년월울 입력 하세요!");
                $("#s_rpt_ym").focus();
                return;
            
            }else if($("#s_rpt_trty_dscd").val() == ""){
                alert("보고조약구분을 선택 하세요!");
                $("#s_rpt_trty_dscd").focus();
                return;
            
            }
        	
        	if(!confirm("배치를 실행 하시겠습니까?")){
        		return;
        	}
        	
            $("#batch_name").val(proc);
            
            $("#form1").attr("action","/system/dataExe/dataExeRun.do");
            $("#form1").submit();
        }
        
        
    </script>
</head>
<body>
    <!-- GNB 영역 -->         
    <%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>               
    
    <!-- LNB 영역 -->
    <%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>       

    <!-- Content 영역 -->
    <div class="content">
        <!-- 타이틀 영역 -->
        <jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
        <!-- ############################################################ -->
        <!-- Coding Area Start -->


        <!-- 검색영역 -->
        <form name="form1" id="form1" method="post" action="/system/listBatch/dataExeRun.do">
            <input type="hidden" name="batch_name" id="batch_name" value="" />
            
            
            <div class="searchWrap">
                <table class="w100">
                    <tr>
                     <td>
                        <table>
                            <tr>
                                <th>보고년월</th>
                                <td><input type="text" id="s_rpt_ym" name="s_rpt_ym" cssClass="AXInput W50"value=""/>
                                </td>
                                <th>보고조약구분</th>
                                <td>
                                    <fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: ALL ::</option>" />
                                </td>
                            </tr>
                        </table>
                     </td>
                     </tr>
                 </table>
            </div>
         </form>
        <!-- //검색영역 -->
        
        <!-- 단락 간격 -->
        <div class="mt40"></div>
        
        <!-- 배치영역 테이블 -->
        <div class="subTitle">
            <ul><li class="txt">데이터마이그레이션</li></ul>
        </div>
        <table class="tableWrap">
            <colgroup>
                <col width="5%" />
                <col width="15%" />
                <col width="*" />
                <col width="10%" />
            </colgroup>
            <thead>
                <tr>
                    <th class="center">순번</th>
                    <th class="center">구분</th>
                    <th class="center">실행배치명</th>
                    <th class="center">실행</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>1</td>
                    <td>계좌원장</td>
                    <td>ACT_DATA_EXE</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('ACT_DATA_EXE');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
                 <tr>
                    <td>2</td>
                    <td>실사대상자</td>
                    <td>DDLG_DATA_EXE</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('DDLG_DATA_EXE');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr> 
                 <tr>
                    <td>3</td>
                    <td>보고대상자</td>
                    <td>RPT_DATA_EXE</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('RPT_DATA_EXE');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>                              
            </tbody>
        </table>        
        <!-- //Coding Area End -->
        <!-- ############################################################ -->
    </div>
    <!-- //Content 영역 -->

    <!-- Footer 영역-->
    <%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>        
</body>
</html>