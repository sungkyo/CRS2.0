<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<style type="text/css">
.AXGrid .AXgridScrollBody .AXGridBody .gridBodyTable tbody tr.noListTr td {
	height: auto;
}
</style>
<script type="text/javascript">
//<![CDATA[
/**
 * Require Files for AXISJ UI Component...
 * Based        : jQuery
 * Javascript   : AXJ.js, AXGrid.js, AXInput.js, AXSelect.js
 * CSS          : AXJ.css, AXGrid.css, AXButton.css, AXInput.css, AXSelecto.css
 */
AXConfig.AXGrid.fitToWidthRightMargin = -1;


var pageNo;
var pageID = "AXGrid";
var AXGrid_instances = [];
var fnObj = {
    pageStart: function(){
        fnObj.grid.bind();

    },
    grid: {
        target: new AXGrid(),
        bind: function(){
            window.myGrid = fnObj.grid.target;

            var getColGroup = function(){
                return [
                		{key:"brchNm"  , label:"관리지점"	 	, width:"50", align:"center"},
                		{key:"custNm"  , label:"고객명"	 		, width:"50", align:"center"},
                		{key:"mblNo"   , label:"고객핸드폰번호"		, width:"50", align:"left",
                			formatter: function(){
                				
                				var format_str = this.item.mblNo;
                				
                				if(this.item.mblNo == ''){
                					alert("핸드폰 번호 미등록 계좌입니다. SMS 발송이 불가합니다.")
                					$("#sendButton").attr("disabled",true);
                				}
                				return format_str;
                			}
                		},
                		{key:"custNo"  , label:"고객번호"		, width:"10" , display:false},
                		{key:"mgBrchCd", label:"관리지점코드"		, width:"10" , display:false},
                		{key:"telNo", label:"지점전화번호"		, width:"0", 
							formatter: function(){
                				var format_str = '<font color="black" onclick="selectSendNo(\''+this.item.telNo+'\');">'+this.item.telNo+'</font>';
                				$("#sendNo").val(this.item.telNo);
                				return format_str;
                			}
                		}
                ];
            };
            myGrid.setConfig({
                targetID    	: "grid00",
                sort        	: true, //정렬을 원하지 않을 경우 (tip
                colHeadTool 	: true, // column tool use
                fitToWidth  	: true, // 너비에 자동 맞춤
                colGroup    	: getColGroup(),
                remoteSort		: false, // 서버에서 정렬을 처리(서버에서 별도 처리 필요)합니다. 헤더 클릭시 'sortBy=cost desc' 형식의 정렬 정보가 ajax 요청에 포함됩니다.
                colHeadAlign	: "center", // 헤드의 기본 정렬 값. colHeadAlign 을 지정하면 colGroup 에서 정의한 정렬이 무시되고 colHeadAlign : false 이거나 없으면 colGroup 에서 정의한 속성이 적용됩니다.
                height			: "200",
                body        : {
                    onclick: function(){
                        //toast.push(Object.toJSON({ "event": "click", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
                    },
                    /* ondblclick 선언하면 onclick 이벤트가 0.25 초 지연 발생 됩니다. 주의 하시기 바람니다. */
                    ondblclick: function(){
                        //toast.push(Object.toJSON({ "event": "dblclick", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
                    	//onDblClickRow(this.item.listgr_cd , this.item.list_cd);
                    },
                    addClass: function(){
                    	// red, green, blue, yellow, white, gray
                        if(this.index % 2 == 0){
                            return "blue";
                        }else{
                            return "white";
                        }
                    },
                    onchangeScroll: function(){
                        //trace(this);
                        for(var i=this.startIndex;i<this.endIndex+1;i++){
                            $("#AXdate_"+i).bindDate({align:"right", valign:"top",
                                onchange:function(){
                                    trace(this.objID);
                                    var myi = this.objID.substr(this.objID.lastIndexOf("_").number()+1);
                                    myGrid.list[myi].regDate = this.value;
                                }
                            });
                        }
                    }
                },
                page: {
                	//2016.05.15 페이징처리 없앰
                	display: false,
                    paging: false,
                    status:{formatter: null}
                },
                emptyListMSG: "<spring:message code='info.nodata.msg' />"
            });
           
        },
        getSelectedItem: function(){
            trace( this.target.getSelectedItem() );
            toast.push('콘솔창에 데이터를 출력하였습니다.');
        }
    },
    emptyList: function(){
    	myGrid.setList({        		
			ajaxUrl:"/mng/common/comm_sm_data.do", 
			ajaxPars: {					
				"tempCust" 	: '${param.tempCust}'
			}, 
			onLoad:function(){
				pageNo = this.page.pageNo;
			}
		});
    },        
	reloadList: function(){
	    myGrid.reloadList();
	}
};
jQuery(document.body).ready(function() {
	fnObj.pageStart();
	fnObj.emptyList();
	
	$(document).on('click', '.btnClose', function(e) {
		closeModal();
	});
	
	$(document).on('click', '.btnConfirm', function(e) {
		
		if(f_is_trim($("#sndMsg").val()) == '' ) {
			alert("내용을 입력해 주세요.");
			$("#sndMsg").focus();
			return ;
		}
		
		if(f_byte_chk($("#sndMsg"), 80, '[내용을 입력]은')){ return;}
		
		if (confirm('SMS를 발송하시겠습니까?') == false) return;
		
		$.ajax({
			url: $("#writeForm").attr("action"),
			type : "post",
			dataType : "json",
			data : $("#writeForm").serialize(),
			timeout : 10000,
			success : function(result){				

				if(result.resultCode == "true"){
					alert(result.resultMsg);
					closeModal();
				}else{
					alert(result.resultMsg);
				}
				
			},
			error:function(request, status, error){
				alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
			}
		});
	});
});

function closeModal() {
	parent.commSMSModal.close();
	if ( parent.sendCallBack ) {
		parent.sendCallBack();
	}
}

function selectSendNo(telNo){
	$("#sendNo").val(telNo);
}

//]]>
</script>
</head>

<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">SMS발송</div>
		<div class="popCont">
		
			<div class="subTitle estGroup mb5" style="position:relative;">
				<ul><li class="txt">SMS 발송 대상자</li></ul>
			</div>
			<div id="grid00" class="estGroup"></div>
			<p>&nbsp;</p>
			<!----- /tableWrap ----->
			<form name="writeForm" id="writeForm" method="post" action="/mng/common/comm_sms_send.do">
				<input type="hidden" name="tempCust" id="tempCust" value="${param.tempCust}"/>
				<input type="hidden" name="smsCompany" id="smsCompany" value="01"/>
                <input type="hidden" name="rptYm" id="rptYm" value="${param.sms_rptYm }"/>
			
			<table class="tableWrap">
				<colgroup>
					<col width="20%" />
					<col width="*" />
				</colgroup>
				<tbody>
					<tr>
						<th>내용</th>
						<td>
							<textarea id="sndMsg" name="sndMsg" class="AXTextarea" style="width:95%; height:80px;">고객님의 납세자번호 확인을 위해 관리지점으로 연락해 주시기 바랍니다.(ionsoft)</textarea>
						</td>
					</tr>
					<tr>
						<th>발신번호</th>
						<td>
							<input type="text" name="sendNo" id="sendNo" value=""<%-- "${userResult.telNo}" --%>/>
						</td>
					</tr>
				</tbody>
			</table>
			
			</form>
			<!----- //tableWrap ----->
			
			<div class="mt10 mb30" style="text-align:center;">
				<button type="button" class="AXButton Blue estGroup btnConfirm" id="sendButton">보내기</button>
				<button type="button" class="AXButton DGray btnClose">닫기</button>
			</div>
			
		</div>
	</div>
	<!-- //popup -->

</body>
</html>