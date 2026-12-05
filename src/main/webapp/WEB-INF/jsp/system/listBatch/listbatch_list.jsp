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
            
            $("#form1").attr("action","/system/listBatch/run.do");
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
        <form name="form1" id="form1" method="post" action="/system/listBatch/run.do">
            <input type="hidden" name="batch_name" id="batch_name" value="" />
            
            
            <div class="searchWrap">
                <table class="w100">
                    <tr>
                     <td>
                        <table>
                            <tr>
                                <th>보고년월</th>
                                <td>
                                    <fc:rptYm id="s_rpt_ym" name="s_rpt_ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
                                </td>
                                <th>보고조약구분</th>
                                <td>
                                    <fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: ALL ::</option>" />
                                </td>
								<th>실행구분</th>
								<td>
									<select id="s_input_dscd" name="s_input_dscd" class="AXSelect" style="width:100px;"  >
										<option value="I">저장</option>
										<option value="D">삭제</option>
									</select>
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
            <ul><li class="txt">시스템정보생성</li></ul>
        </div>
        <table class="tableWrap">
            <colgroup>
                <col width="5%" />
                <col width="15%" />
                <col width="15%" />
                <col width="20%" />
                <col width="35%" />
                <col width="10%" />
            </colgroup>
            <thead>
                <tr>
                    <th class="center">순번</th>
                    <th class="center">구분</th>
                    <th class="center">실행배치명</th>
                    <th class="center">선행작업</th>
                    <th class="center">설명</th>
                    <th class="center">실행</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>1</td>
                    <td>임직원정보생성</td>
                    <td>CREATE_SYS_EMP</td>
                    <td></td>
                    <td>임직원정보 생성(FATCA만 실행)</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_SYS_EMP');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
                
            </tbody>
        </table>
        
        <div class="subTitle">
            <ul><li class="txt">기본정보생성</li></ul>
        </div>
        <table class="tableWrap">
            <colgroup>
                <col width="5%" />
                <col width="15%" />
                <col width="15%" />
                <col width="20%" />
                <col width="35%" />
                <col width="10%" />
            </colgroup>
            <thead>
                <tr>
                    <th class="center">순번</th>
                    <th class="center">구분</th>
                    <th class="center">실행배치명</th>
                    <th class="center">선행작업</th>
                    <th class="center">설명</th>
                    <th class="center">실행</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>1</td>
                    <td>상품생성</td>
                    <td>CREATE_MAT_PRD</td>
                    <td></td>
                    <td>상품별 보고 및 제외 상품 생성(보고조약별 실행)</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_MAT_PRD');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
                <tr>
                    <td>2</td>
                    <td>고객정보생성</td>
                    <td>CREATE_M_CUST</td>
                    <td></td>
                    <td>ionsoft 고객정보 생성(FATCA만 실행)</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_M_CUST');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
                <tr>
                    <td>3</td>
                    <td>계좌기본생성</td>
                    <td>CREATE_M_ACT</td>
                    <td>고객기본생성</td>
                    <td>ionsoft 계좌잔액 생성하며, 보고조약별 잔액기준일, 기준환율 같은 FATCA만 생성하며, 다른 경우 조약별 생성</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_M_ACT');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
                <tr>
                    <td>4</td>
                    <td>예외법인생성</td>
                    <td>CREATE_XCP_CRP</td>
                    <td>고객기본생성</td>
                    <td>ionsoft 금융, 국가, 상장 법인 제외 법인 생성</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_XCP_CRP');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>                                
                <tr>
                    <td>5</td>
                    <td>동일인추정</td>
                    <td>CREATE_SMPR_ASM</td>
                    <td>고객기본생성</td>
                    <td>ionsoft 동일인 추정 정보 생성(FATCA만 실행)</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_SMPR_ASM');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
                <tr>
                    <td>6</td>
                    <td>동일인고객기본</td>
                    <td>CREATE_SMPR_CUST</td>
                    <td>동일인 지정 완료</td>
                    <td>조약별로 생성</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_SMPR_CUST');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
            </tbody>
        </table>
        
        <div class="subTitle">
            <ul><li class="txt">실사정보생성</li></ul>
        </div>
        <table class="tableWrap">
            <colgroup>
                <col width="5%" />
                <col width="15%" />
                <col width="15%" />
                <col width="20%" />
                <col width="35%" />
                <col width="10%" />
            </colgroup>
            <thead>
                <tr>
                    <th class="center">순번</th>
                    <th class="center">구분</th>
                    <th class="center">실행배치명</th>
                    <th class="center">선행작업</th>
                    <th class="center">설명</th>
                    <th class="center">실행</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>1</td>
                    <td>실사기본 배치</td>
                    <td>CREATE_M_DDLG</td>
                    <td></td>
                    <td>실사기간 전에 생성 실사대상자를 생성(보고조약별 실행)</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_M_DDLG');">
                            <!-- 실행 -->
                                            실행
                        </button>
                    </td>
                </tr>
            </tbody>
        </table>
        
        <div class="subTitle">
            <ul><li class="txt">보고정보생성</li></ul>
        </div>
        <table class="tableWrap">
            <colgroup>
                <col width="5%" />
                <col width="15%" />
                <col width="15%" />
                <col width="20%" />
                <col width="35%" />
                <col width="10%" />
            </colgroup>
            <thead>
                <tr>
                    <th class="center">순번</th>
                    <th class="center">구분</th>
                    <th class="center">실행배치명</th>
                    <th class="center">선행작업</th>
                    <th class="center">설명</th>
                    <th class="center">실행</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>1</td>
                    <td>보고대상생성 배치</td>
                    <td>CREATE_RPT_PRV_CRP</td>
                    <td></td>
                    <td>각 지점별로 실사 마감 후 보고서대상 생성(보고조약별 실행)</td>
                    <td class="center">
                        <button class="AXButton Blue" type="button" onclick="whenSubmit('CREATE_RPT_PRV_CRP');">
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