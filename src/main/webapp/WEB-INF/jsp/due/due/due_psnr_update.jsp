<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>


	<!-- Page Script 영역 -->
	<script type="text/javascript">
		

		//전역에서 객체 정의
		var cntryDueList = [];	//조세목적상 거주지
		var _MODAL1 = new AXModal();
		
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");
			
			//이벤트 정의
			initEvent();
			
			//고객기본정보 지정
			initCustInfo();
			
		});
		
		//고객기본정보 지정
		function initCustInfo(){
			
			//고객번호
			var custNo = $.trim($("#custNo").val());
			if(custNo == ""){
				return;
			}
			
			
			//개인본인확인서 조회
			$.ajax({
				url: '/due/due/duePsnrData.do'
				, type: 'post'
				, data: "s_cust_no=" + custNo
            	, async: false
                , dataType: 'JSON'
				, success: function(cust) {

   					if (cust != null && (typeof cust.cust_no != 'undefined')) {
   						
   						//1. 고객 인적 사항
   						var custNo = cust.cust_no;
   						var custNm = cust.cust_nm;
   						var cntryCd = cust.cntry_cd;
   						var custCntryCd = cust.cntry_cd;
   						//var custCntryCd = "";
   						var custCntryCdNm = cust.cntry_cd_nm;
   						var birthDt = cust.birth_dt;
   						var post = cust.post;
   						var baseAddr = cust.base_addr;
   						var dtlAddr = cust.dtl_addr;
   						var telNo = cust.tel_no;
   						var telNo0 = '';
   						var telNo1 = '';
   						var telNo2 = '';
   						var telNo3 = '';

   						if (telNo != null && telNo != '' && telNo.split('-').length == 4) {
   							telNo0 = telNo.split('-')[0];
   							telNo1 = telNo.split('-')[1];
   							telNo2 = telNo.split('-')[2];
   							telNo3 = telNo.split('-')[3];
   						}

   						if (telNo != null && telNo != '' && telNo.split('-').length == 3) {
   							telNo1 = telNo.split('-')[0];
   							telNo2 = telNo.split('-')[1];
   							telNo3 = telNo.split('-')[2];
   						}
   						
   						$('#custNo').val(custNo);
   						$('#custNm').val(custNm);
   						$('#cntryCd').val(cntryCd);
   						try{
   							$('#custCntryCd').val(custCntryCd);
   						}catch(err){
   							alert(err);
   							try{
   								document.writeForm.custCntryCd.value=custCntryCd;
   								// document.getElementById("custCntryCd").value=custCntryCd;
   							}catch(er){
   								alert(er);
   							}
   						}
   						$('#custCntryCdNm').val(custCntryCdNm);
   						$('#birthDt').val(birthDt);
   						$('#telNo0').val(telNo0);
   						$('#telNo1').val(telNo1);
   						$('#telNo2').val(telNo2);
   						$('#telNo3').val(telNo3);
   						$('#post').val(post);
   						$('#baseAddr').val(baseAddr);
   						$('#dtlAddr').val(dtlAddr);
   						$('#engAdrs').val(cust.eng_adrs);
						//생년월일 형식적용을 위한 포커싱
   						$('#birthDt').focus();
   						$('#s_cust_no').focus();
   						
   						
   						//2. 해외 거주자 여부 확인
   						// 2-가
   						$('input[name=usLiveKnd][value="' + cust.us_live_knd + '"]').prop('checked', true);
   						$('input[name=otherLiveYn][value="' + cust.other_live_yn + '"]').prop('checked', true);
   						$('input[name=notLiveYn][value="' + cust.not_live_yn + '"]').prop('checked', true);
						$("#usLiveKnd").change();
						$("#otherLiveYn").change();
						$("#notLiveYn").change();
   						
   						// 2-나
   						$('#custLsNm').val(cust.cust_ls_nm);
   						$('#custFsNm').val(cust.cust_fs_nm);
   						$('#resCntryCd').val(cust.res_cntry_cd);
   						$('#resCntryNm').val(cust.res_cntry_cd_nm);
   						$('#resBaseAddr').val(cust.res_base_addr);
   						$('#resDtlAddr').val(cust.res_dtl_addr);
   						
   						
   						//조세목적상 거주지
   						var cntry_cnt = parseInt(cust.cntry_cnt, 10);
   						if (cntry_cnt > 0) {
   							$('#cntryCd1').val(cust.list_1.tax_cntry_cd);
   							$('#cntryCdNm1').val(cust.list_1.tax_cntry_cd_nm);
   							$('#tinNo1').val(cust.list_1.tin_no);
   							$('input[name=unrptKnd1][value="' + cust.list_1.unrpt_knd + '"]').prop('checked', true);
   							
   							$('#unrptRsn').val(cust.list_1.unrpt_rsn);
   							$("#cntryCd1").change();
   						}
   						if (cntry_cnt > 1) {
   							$('#cntryCd2').val(cust.list_2.tax_cntry_cd);
   							$('#cntryCdNm2').val(cust.list_2.tax_cntry_cd_nm);
   							$('#tinNo2').val(cust.list_2.tin_no);
   							$('input[name=unrptKnd2][value="' + cust.list_2.unrpt_knd + '"]').prop('checked', true);
   							$("#cntryCd2").change();
   						}
   						if (cntry_cnt > 2) {
   							$('#cntryCd3').val(cust.list_3.tax_cntry_cd);
   							$('#cntryCdNm3').val(cust.list_3.tax_cntry_cd_nm);
   							$('#tinNo3').val(cust.list_3.tin_no);
   							$('input[name=unrptKnd3][value="' + cust.list_3.unrpt_knd + '"]').prop('checked', true);
   							$("#cntryCd3").change();
   						}
   						
   						//3. 대리인 정보
   						$('#reprsntNm').val(cust.reprsnt_nm);
   						$('#reprsntEngNm').val(cust.reprsnt_eng_nm);
   						$('#reprsntLsNm').val(cust.reprsnt_ls_nm);
   						$('#reprsntFsNm').val(cust.reprsnt_fs_nm);
   						

   					}else{
	            		alert("해당 고객이 존재 하지 않습니다.");
   					}
					
				}	
				, error: function(data) {
					alert("서버접속이 원활 하지 않습니다!");
				}	
			});
		}
		
		
		
		//이벤트 지정
		function initEvent() {
			
			//달력설정
			$("#birthDt").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
			
			
			// 미국 선택
			$(document).on('click', 'input[name=usLiveKnd]', function(e) {
				var tempLiveKnd = $(this).prop('checked');
				$('input[name=usLiveKnd]').prop('checked', false);		
				$(this).prop('checked', tempLiveKnd);
				
				$('input[name=notLiveYn]').prop('checked', false);
			});
			// 해외거주
			$(document).on('click', 'input[name=otherLiveYn]', function(e) {
				var tempLiveYn = $(this).prop('checked');
				$('input[name=otherLiveYn]').prop('checked', false);
				$(this).prop('checked', tempLiveYn);
				
				$('input[name=notLiveYn]').prop('checked', false);
			});
			// 해외거주 - 해당사항 없음
			$(document).on('click', 'input[name=notLiveYn]', function(e) {
				if ($(this).prop('checked') == true) {
					$('input[name=usLiveKnd]').prop('checked', false);
					$('input[name=otherLiveYn]').prop('checked', false);
				} else {
					
				}
			});
			
			$(document).on('click', '#writeForm input[type=checkbox]', function(e) {
				setForm();
			});
			
			$(document).on('click', '.btnPostSearch', function(e) {
				getPostSearch();
			});
			
			$(document).on('click', 'input[name=forgeinYn]', function(e) {	
				if ($(this).prop('checked') == true) {
					$('#post').val("00000");
					$('#baseAddr').val("");
					$('#dtlAddr').val("");
					$('#baseAddr').attr("readonly", false);
					
				}else{
					$('#post').val("");
					$('#baseAddr').val("");
					$('#dtlAddr').val("");
					$('#baseAddr').attr("readonly", true);
					
				}
			});
			
			$(document).on('change', 'input[name^=cntryCd]', function() {
				var index = $(this).data('index');
				if (typeof(index) == 'undefined' || !index) return;
				
				var cd = $(this).val();
				if (cd == 'US') {
					$('input[type=radio][name=unrptKnd' + index + ']').prop('checked', false);
					$('input[type=radio][name=unrptKnd' + index + ']').prop('disabled', 'disabled');
				} else {
					$('input[type=radio][name=unrptKnd' + index + ']').removeProp('disabled');
				}		
			});
		}
		
		//입력값에 따른 폼 요소들의 상태 변경
		function setForm() {
			var isNot = ($('input[name=notLiveYn]:checked').length > 0) ? true : false;
			if (isNot == true) {
				$('#opt1 .fcDisabledBackground').remove();
				$('<div class="fcDisabledBackground" style=""></div>').appendTo($('#opt1'));
				
				removeChildValues($('#opt1'));
			} else {
				$('#opt1 .fcDisabledBackground').remove();
			}
		}
		
		//폼 초기화
		function clearWriteForm() {
			var form = $('#writeForm');
			form.find('input[type=hidden]').each(function() {
				$(this).val('');
			});
			form.find('input[type=text]').each(function() {
				$(this).val('');
			});
			form.find('input[type=checkbox]').each(function() {
				$(this).prop('checked', false);
			});
			form.find('input[type=checkbox]').each(function() {
				$(this).prop('checked', false);
			});
		}
		
		//조세목적상거주지 정보 삭제
		function removeCntryDue(gubun){
			$('#cntryCd' + gubun).val('');
			$('#cntryCdNm' + gubun).val('');
			$('#tinNo' + gubun).val('');
			$('input[name="unrptKnd' + gubun + '"]').prop('checked', false)
		}
		
		//국가선택 팝업
		function popupSearchNation(gubun){
			$("#pVal").val(gubun);
			if (gubun=="0"){
				$("#sCntryCdNm").val($("#resCntryNm").val());
			} else if (gubun=="1"){
				$("#sCntryCdNm").val($("#cntryCdNm1").val());
			}else if (gubun=="2"){
				$("#sCntryCdNm").val($("#cntryCdNm2").val());
			}else if (gubun=="3"){
				$("#sCntryCdNm").val($("#cntryCdNm3").val());			
			}
			
			/**
			var win = window.open('', 'searchnation', 'width=500, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			$("#searchForm").attr({
				action 	: "/mng/common/search_nation_page.do",
				target	: "searchnation",
				method	: "post"
			}).submit();
			*/
			
			//파라미터추출
			var param = FormParam($("#searchForm"));
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/mng/common/search_nation_page.do",
				pars:param.queryToObject(),
				method:"post",
				width:500,
				closeByEscKey:true
			});		
			
			//var win = window.open('/mng/common/search_nation_page.do?pop=Y&pVal=' + gubun, 'searchnation', 'width=500, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			//win.focus();
		}

		//국가선택 팝업에서 국가 선택 이벤트 처리
		function goSelectNation(nationInfo, gubun) {
			
			if(gubun == "1" || gubun == "2" || gubun == "3"){
				var cntry = nationInfo.cntryCd;
				var cntry1 = $("#cntryCd1").val();
				var cntry2 = $("#cntryCd2").val();
				var cntry3 = $("#cntryCd3").val();
				
				if(cntry == cntry1 || cntry == cntry2 || cntry == cntry3){
					alert("이미 동일한 국가가 선택되어 있습니다.");
					return;
				}
			}
			
			
			if (gubun=="0"){
				$("#resCntryCd").val(nationInfo.cntryCd);
				$("#resCntryNm").val(nationInfo.cntryCdNm);
				$("#resCntryCd").change();
			} else if (gubun=="1"){
				$("#cntryCd1").val(nationInfo.cntryCd);
				$("#cntryCdNm1").val(nationInfo.cntryCdNm);
				$("#cntryCd1").change();
			}else if (gubun=="2"){
				$("#cntryCd2").val(nationInfo.cntryCd);
				$("#cntryCdNm2").val(nationInfo.cntryCdNm);
				$("#cntryCd2").change();
			}else if (gubun=="3"){
				$("#cntryCd3").val(nationInfo.cntryCd);
				$("#cntryCdNm3").val(nationInfo.cntryCdNm);			
				$("#cntryCd3").change();
			}		
		}
		
		//국가번호 팝업
		function popupSearchNationNum(gubun){	
			
			$("#etc1").val($("#telNo0").val());	
			
			/**
			var win = window.open('', 'searchnationnum', 'width=500, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			$("#searchForm2").attr({
				action 	: "/mng/common/search_nationnum_page.do",
				target	: "searchnationnum",
				method	: "post"
			}).submit();
			*/
			//var win = window.open('/mng/common/search_nationnum_page.do?pop=Y&etc1=' + $("#telNo0").val(), 'searchnationnum', 'width=500, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			//win.focus();
			
			//파라미터추출
			var param = FormParam($("#searchForm2"));
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/mng/common/search_nationnum_page.do",
				pars:param.queryToObject(),
				method:"post",
				width:500,
				closeByEscKey:true
			});	
		}

		//국가번호 팝업에서 국가 번호 이벤트 처리
		function goSelectNationNum(nationInfo, gubun) {		
			$("#telNo0").val(nationInfo.etc1);		
		}

		//우편번호 팝업
		function getPostSearch(srcId){
			/**
			var win = window.open('', 'searchpost', 'width=700, height=600, location=no, menubar=no, resizable=no, toolbar=no');
			$("#searchForm").attr({
				action 	: "/mng/common/search_post_page.do",
				target	: "searchpost",
				method	: "post"
			}).submit();
			*/
			//var win = window.open('/mng/common/search_post_page.do?pop=Y', 'searchpost', 'width=700, height=600, location=no, menubar=no, resizable=no, toolbar=no');
			//win.focus();
			
			//파라미터추출
			var param = FormParam($("#searchForm"));
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/mng/common/search_post_page.do",
				pars:param.queryToObject(),
				method:"post",
				width:700,
				closeByEscKey:true
			});	
		}

		//우편번호 지정
		function goSelectAddr(item) {
			//console.log(item);
			$('#post').val(item.zip);
			$('#baseAddr').val(item.doNm + ' ' + item.cityNm+ ' ' + item.dongNm);
			$('#engAdrs').val(item.engAdrs);
			$('#dtlAddr').focus();//engAdrs
		}

		//영문주소 변경
		function convertEng(targetIds){
			
			var engAdrSts = "";// A: 우편번호 검색 없이 불러온 데이타 값
			//버튼 클릭시  거주지 주소 복사 여부 메시지 출력 
			//저장 확인
			if($('#dtlAddr').val()==""||$('#dtlAddr').val()==null){
				alert("상세주소를 입력하여 주십시오.");
				$('#dtlAddr').focus();
				return false;
			}
			if(confirm("고객 인적 사항 거주지 주소를 복사하시겠습니까?")){
				$('#resBaseAddr').val($('#baseAddr').val());
				$('#resDtlAddr').val($('#dtlAddr').val());
			}
			

			if($('#engAdrs').val()==""||$('#engAdrs').val() == null ){
				engAdrSts = "A";
			}else{
				engAdrSts = "B";
				$("#resBaseAddr").val($('#engAdrs').val());
				targetIds = targetIds.replace("resBaseAddr:","");
			}
			//alert(engAdrSts+"\n"+targetIds);
			//변경대상 파라미터 (파라미터name prefix가 반드시 _eng_로 시작되어야 함)
			var param = "";
			var tartidArr = targetIds.split(":");
			//alert("tartidArr.length="+tartidArr.length);
			if(tartidArr != null && tartidArr.length > 0){
				for(var i = 0; i < tartidArr.length; i++){
					param += "_eng_" + tartidArr[i] + "=" + $("#" + tartidArr[i]).val() + "&";
				}
				param = param.substring(0, param.length -1);
				
				$.ajax({
					url: '/mng/common/convert_hangultoeng.do'
					, type: 'post'
					, data: param
					, success: function(data) {
						
						var ii = 0;
						$.each(data, function(key, value){
							
							ii++;
							key = key.replace("_eng_", "");
							if(value!=""&&key!=""){
								try{
									var engAry=value.split(" ");
									var engV = "";
									if(engAry.length>0){
										for(var ii=(engAry.length-1);ii>-1;ii--){
											
											engV += ii==(engAry.length-1)?""+engAry[ii]:" "+engAry[ii];
										}
									} 
								}catch(err){
									alert(err);
								}
							//	$("#" + key).val(value);
								$("#" + key).val(engV);
								
							}
						});
						
					}	
					, error: function(data) {
						alert("서버접속이 원활 하지 않습니다!");
					}	
				});
			}
		}

		function convertSort(targetIds){

			var tartidArr = targetIds.split(":");
			
			if(tartidArr != null && tartidArr.length > 0){
				for(var i=0;i<tartidArr.length;i++){
					var arg = $("#" + tartidArr[i]).val();
					
					var engAry=arg.split(" ");
					var engV = "";
	
					if(engAry!=null&&engAry.length>0){ 
						for(var ii=(engAry.length-1);ii>-1;ii--){
							
							engV += ii==(engAry.length-1)?""+engAry[ii]:" "+engAry[ii];
						}
						$("#" + tartidArr[i]).val(engV)
					}
				}
			}
		}
		//폼 입력값 유효성 검사
		function validateForm() {
			
			if (isValidById('custNm', '고객명') == false) return false;
			if (isValidById('birthDt', '생년월일') == false) return false;
			if (isValidById('telNo0', '국가번호') == false) return false;
			if (isValidById('telNo1', '전화번호') == false) return false;
			if (isValidById('telNo2', '전화번호') == false) return false;
			if (isValidById('telNo3', '전화번호') == false) return false;
			if (isValidById('post', '우편번호') == false) return false;
			if (isValidById('baseAddr', '거주지 주소') == false) return false;
			if (isValidById('dtlAddr', '거주지 상세주소') == false) return false;
			
			// 미국거주 선택여부
			var usCnt = $('input[name=usLiveKnd]:checked').length;
			// 미국,한국 이외 선택여부
			var otherCnt = $('input[name=otherLiveYn]:checked').length;
			// 미국,한국 이외 선택여부
			var notCnt = $('input[name=notLiveYn]:checked').length;
			
			if (usCnt + otherCnt + notCnt == 0) {
				alert('해외 거주자 여부를 선택해 주세요.');
				$('#usLiveKnd0').focus();
				return false;
			}
			
			cntryDueList = [];
			// 한국외 거주자의 경우 처리
			if (usCnt + otherCnt > 0) {
				if (isValidById('custLsNm', '영문성명') == false) return false;
				if (isValidById('custFsNm', '영문성명') == false) return false;
				if (isValidById('resCntryCd', '국가코드') == false) return false;
				
				if(common.string.isEngEmpty($("#resBaseAddr")) == false){
					alert("현재 거주지 주소는 영문 또는 숫자만 입력 가능 합니다.");
					$("#resBaseAddr").focus();
					return false;
				}
				if(common.string.isEngEmpty($("#resDtlAddr")) == false){
					alert("현재 거주지 주소는 영문 또는 숫자만 입력 가능 합니다.");
					$("#resDtlAddr").focus();
					return false;
				}

				// 첫번째 국가코드 입력확인
				if (isValidById('cntryCd1', '조세목적상 거주지 국가') == false) return false;
				
				var isUnrpt = false;
				for (var i=1; i<=3; i++) { 
					//조세목적상 거주지
					var cntryCd = $('#cntryCd' + i).val();
					var tinNo = $('#tinNo' + i).val();
					var unrptKnd = '';
					if ($('input[name=unrptKnd' + i + ']:checked').length > 0) {
						unrptKnd = $('input[name=unrptKnd' + i + ']:checked').val();
					}
					
					// 입력한 항목이 없을 경우 skip
					if (cntryCd == '' && tinNo == '' && unrptKnd == '') continue;
					
					if (cntryCd == 'US' && tinNo == '') {
						alert('미국은 납세자번호를 미제출할 수 없습니다.');
						$('#tinNo' + i).focus();
						return false;
					}
					if (tinNo == '' && unrptKnd == '') {
						alert('납세자번호를 입력하거나 미제출 사유를 선택하세요.');
						$('#cntryCdNm' + i).focus();
						return false;
					}
					if ((tinNo != '' || unrptKnd != '') && cntryCd == '') {
						alert('조세목적상 거주지 국가를 선택하세요.');
						$('#tinNo' + i).focus();
						return false;
					}
					
					if (unrptKnd != '') isUnrpt = true;
					
					cntryDueList.push({cntryCd:cntryCd, tinNo:tinNo, unrptKnd:unrptKnd, unrptRsn:$('#unrptRsn').val()});
				}
				
				// 미취득 사유
				var unrptRsn = $('#unrptRsn').val();
				if (isUnrpt == true && unrptRsn == '') {
					alert('미제출 사유를 입력하세요.');
					$('#unrptRsn').fucus();
					return false;
				}
			}
			
			if(usCnt>0){
				if($("#cntryCd1").val()!="US" && $("#cntryCd2").val()!="US" && $("#cntryCd3").val()!="US"){
					alert("미국 거주자에 해당하는 경우 조세목적상 거주지에 미국이 포함되어야 합니다.");
					return false;
				}
			}
		}
		
		//입력항목 검사
		function isValidById(id, label, length) {
			var val = $('#'+id).val();
			if (val == '') {
				alert(label + '을(를) 입력하세요.');
				$('#'+id).focus();
				return false;
			}
			
			if ((typeof length != 'undefined') && isNaN(length) == false) {
				if (val.length != length) {
					alert(label + '을(를) 정확히 입력하세요.');
					$('#'+id).focus();
					return false;
				}
			}
			return true;
		}
		
		
		//저장
		function whenSave() {
			//유효성 검사
			if (validateForm() == false) {
				return;
			}
			
			//저장 확인
			if(!confirm("본인확인서를 저장 하시겠습니까?")){
				return;
			}
			
			//전송폼 생성및 비활성화 필드 활성화
			var form = $('#writeForm').clone();
			form.find('input:disabled').prop('disabled', false);
			
			//전화번호
			var telNo = $('#telNo0').val() + '-' + $('#telNo1').val() + '-' + $('#telNo2').val() + '-' + $('#telNo3').val();
			$('<input type="hidden" name="telNo" />').val(telNo).appendTo(form);
			
			//조세목적상 거주지 
			if(cntryDueList != null && cntryDueList.length > 0){
				//조세목적상 거주지가 있는경우				
				$('<input type="hidden" name="list_size" />').val(cntryDueList.length).appendTo(form);
				for (var i = 0; i < cntryDueList.length; i++) {
					$('<input type="hidden" name="list_'+ (i) +'_taxCntryCd" />').val(cntryDueList[i].cntryCd).appendTo(form);	//국가코드
					$('<input type="hidden" name="list_'+ (i) +'_tinNo" />').val(cntryDueList[i].tinNo).appendTo(form);			//TIN번호
					$('<input type="hidden" name="list_'+ (i) +'_unrptKnd" />').val(cntryDueList[i].unrptKnd).appendTo(form);	//미제출사유코드
					$('<input type="hidden" name="list_'+ (i) +'_unrptRsn" />').val(cntryDueList[i].unrptRsn).appendTo(form);	//미제출사유
				}
			}
			

			//저장대상자 재지정
			$("#s_cust_no").val($.trim($("#custNo").val()));
			$("#s_cust_nm").val($.trim($("#custNm").val()));
			
			//저장
			$.ajax({
				url: '/due/due/psnr/updateExecute.do'
				, type: 'post'
				, data: form.serialize()
				, async: false
				, success: function(result) {
					if(result.resultCode == "true"){
    					//성공
						alert('저장되었습니다.');
    					
    					//재조회
    					whenSubmit();
    				}else{
    					//실패
						alert('저장 중 오류가 발생했습니다.');
    				}
				}
			});
		}

		
	</script>

	<div class="dueContent" style="margin: 20px;">
		
		<!-- 단락간격 -->
		<div class="mt20" style="clear: both;"></div>
		
		
		<form name="searchForm" id="searchForm" method="post" action="">
			<input type="hidden" name="pop" id="pop" value="N"/>
			<input type="hidden" name="modal_name" id="modal_name" value="_MODAL1"/>
			<input type="hidden" name="pVal" id="pVal" value=""/>
			<input type="hidden" name="sCntryCdNm" id="sCntryCdNm" value=""/>
		</form>
		<form name="searchForm2" id="searchForm2" method="post" action="/mng/common/search_nationnum_page.do">
			<input type="hidden" name="pop" id="pop" value="N"/>
			<input type="hidden" name="modal_name" id="modal_name" value="_MODAL1"/>		
			<input type="hidden" name="pVal" id="pVal" value=""/>
			<input type="hidden" name="etc1" id="etc1" value=""/>
		</form>
	
		<form name="writeForm" id="writeForm" method="post" action="/ready/info/insert_page.do">
			<input type="hidden" name="custNo" id="custNo" value="${rmap.param.s_cust_no }"/>
			<input type="hidden" name="cntryCd" id="cntryCd" value=""/>
			<input type="hidden" name="dueSts" id="dueSts" value=""/>
			

			<div class="subTitle">
				<ul><li class="txt">1. 고객 인적 사항</li></ul>
			</div>
			<table class="tableWrap">
				<colgroup>
					<col width="10%" /><col width="10%" /><col width="30%" /><col width="20%" /><col width="30%" />
				</colgroup>
				<tbody>
					<tr>
						<th style="text-align:center;" colspan="2">고객명</th>
						<td>
							<input type="text" name="custNm" id="custNm" value="" class="AXInput W300" readonly="readonly"/>
						</td>
						<th style="text-align:center;">국가코드</th>
						<td colspan="4">
							<input type="text" name="custCntryCd" id="custCntryCd" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="custCntryCdNm" id="custCntryCdNm" value="" class="AXInput W100" readonly/>&nbsp;
						</td>
					</tr>
					<tr>
						<th style="text-align:center;" colspan="2">생년월일</th>
						<td>
							<div style="position:relative;" >
								<input type="text" name="birthDt" id="birthDt" value="" numberOnly="true" class="AXInput W100" maxlength="8" />
							</div>	
						</td>
						<th style="text-align:center;">전화번호</th>
						<td>
							국가번호 : <input type="text" name="telNo0" id="telNo0" value="" numberOnly="true" maxlength="3" class="AXInput W50" />
							<a href="javascript:popupSearchNationNum('0')"><img src="/images/common/btn_search.gif"></a><br/><br/>
							<input type="text" name="telNo1" id="telNo1" value="" numberOnly="true" maxlength="3" class="AXInput W30" /> - 
							<input type="text" name="telNo2" id="telNo2" value="" numberOnly="true" maxlength="4" class="AXInput W50" /> - 
							<input type="text" name="telNo3" id="telNo3" value="" numberOnly="true" maxlength="4" class="AXInput W50" />
						</td>
					</tr>
					<tr>
						<th style="text-align:center;" rowspan="3">거주지</th>
						<th style="text-align:center;">우편번호</th>
						<td colspan="3">
							<input type="text" name="post" id="post" value="" numberOnly="true" class="AXInput W100" readonly/>
							<button type="button" class="AXButtonSmall Blue btnPostSearch" >검색</button>
							
							<input type="checkbox" name="forgeinYn" id="forgeinYn" value="Y">
							<font color="blue"><b>*해외거주지주소 여부</b></font> 
						</td>
					</tr>
					<tr>
						<th style="text-align:center;">주소</th>
						<td colspan="3">
							<input type="text" name="baseAddr" id="baseAddr" value="" class="AXInput" style="width:80%" readonly/>
							<input type="hidden" name="engAdrs" id="engAdrs" value="" class="AXInput" style="width:80%" readonly/>
						</td>
					</tr>
					<tr>
						<th style="text-align:center;">상세주소</th>
						<td colspan="3">
							<input type="text" name="dtlAddr" id="dtlAddr" value="" class="AXInput" style="width:80%"/>
						</td>
					</tr>
				</tbody>
			</table>
			
			
			<div class="subTitle">
				<ul><li class="txt">2. 해외 거주자 여부 확인</li></ul>
			</div>
			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="5%" /><col width="10%" /><col width="15%" /><col width="15%" /><col width="15%" /><col width="35%" />
				</colgroup>
				<tbody>
					<tr>
						<th colspan="6">가. 다음중 해당란에 체크(√)해 주시기 바랍니다.(①과 ②는 중복 선택이 가능합니다.)</th>
						<th style="text-align:center;">
							선택(√)
						</th>
					</tr>
					<tr>
						<td colspan="6">①  미국 거주자에 해당하는 경우 해당유형을 선택해 주시기 바랍니다.</td>
						<td style="padding-left:10px;">
							<fc:checkbox upperCd="716" id="usLiveKnd0" name="usLiveKnd" cssClass="usLiveKnd" labelClass="labelNone" value="01" /><br/>
							<fc:checkbox upperCd="716" id="usLiveKnd1" name="usLiveKnd" cssClass="usLiveKnd" labelClass="labelNone" value="02" /><br/>
							<fc:checkbox upperCd="716" id="usLiveKnd2" name="usLiveKnd" cssClass="usLiveKnd" labelClass="labelNone" value="03" />							
						</td>
					</tr>
					<tr>
						<td colspan="6">②  한국,미국 이외에 국가(또는 지역)에 조세목적상 거주지가 있음</td>
						<td style="text-align:center;">
							<input type="checkbox" name="otherLiveYn" id="otherLiveYn" value="Y">							
						</td>
					</tr>
					<tr>
						<td colspan="6">③ ①, ② 모두 해당사항없음</td>
						<td style="text-align:center;">
							<input type="checkbox" name="notLiveYn" id="notLiveYn" value="Y"> 							
						</td>
					</tr>

					<tr>
						<th colspan="7">나. 가.에서 ①또는 ②에 표기한 경우 영문성명, 영문주소, 조세목적상 거주지 및 납세자번호(TIN: Taxpayer Identification Number)등을 작성해<br/> 주시기 바랍니다.</th>
					</tr>
				</tbody>
			</table>
			<div id="opt1" style="position:relative;">
				<table class="tableWrap">
					<colgroup>
						<col width="5%" /><col width="5%" /><col width="10%" /><col width="15%" /><col width="15%" /><col width="15%" /><col width="35%" />
					</colgroup>
					<tbody>
						<tr>
							<th colspan="2" style="text-align:center;border-top-style:hidden;">영문성명</th>
							<th style="text-align:center;border-top-style:hidden;">성(Sur<br/>Name)</th>
							<td colspan="2" style="border-top-style:hidden;">
	 							<input type="text" name="custLsNm" id="custLsNm" value="" alphaOnly="true" class="AXInput W200" data-preserve="Y" />
							</td>
							<th style="text-align:center;border-top-style:hidden;">명(Given<br/>Name)</th>
							<td style="border-top-style:hidden;">
								<input type="text" name="custFsNm" id="custFsNm" value="" alphaOnly="true" class="AXInput W200" />
							</td>
						</tr>
						<tr>
							<th rowspan="3" colspan="2" style="text-align:center;">현재 거주지<br/>주소 (영문)</th>
							<th style="text-align:center;">국가코드</th>
							<td colspan="4">
								<input type="text" name="resCntryCd" id="resCntryCd" value="" class="AXInput W50" disabled/>&nbsp;
								<input type="text" name="resCntryNm" id="resCntryNm" value="" class="AXInput W100" readonly/>&nbsp;
								<a href="javascript:popupSearchNation('0')"><img src="/images/common/btn_search.gif"></a>
							</td>
						</tr>
						<tr>
							<th style="text-align:center;">주소</th>
							<td colspan="4">
								<input type="text" name="resBaseAddr" id="resBaseAddr" value="" class="AXInput" style="width:80%"/>
							</td>
						</tr>
						<tr>
							<th style="text-align:center;">상세주소</th>
							<td colspan="4">
								<input type="text" name="resDtlAddr" id="resDtlAddr" value="" class="AXInput" style="width:80%" />
								<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('resBaseAddr:resDtlAddr');return false;">영문변환</button>
								<!-- button class="AXButtonSmall Gray" type="button" id="btn_search1" onclick="convertSort('resBaseAddr:resDtlAddr');return false;">정렬변경</button -->
							<input type="hidden" name="arg1" id="arg1" value="">
							</td>
						</tr>
					</tbody>
				</table>
				<table class="tableWrap">
					<colgroup>
						<col width="5%" /><col width="5%" /><col width="10%" /><col width="15%" /><col width="15%" /><col width="15%" /><col width="35%" />
					</colgroup>
					<tbody>
						<tr>
							<th colspan="4" style="text-align:center;border-top-style:hidden;">조세목적상 거주지 국가명(영문)</th>
							<th colspan="2" style="text-align:center;border-top-style:hidden;">납세자번호(TIN: SSN 또는 ITIN)</th>
							<th style="text-align:center;border-top-style:hidden;">납세자번호 미제출 사유<br/>(미국은 미제출 불가)</th>
						</tr>
						<tr>
							<td style="text-align:center;"><b>1</b></td>
							<td colspan="3">
								<input type="text" name="cntryCd1" id="cntryCd1" value="" class="AXInput W50" data-index="1" disabled/>&nbsp;
								<input type="text" name="cntryCdNm1" id="cntryCdNm1" value="" class="AXInput W100" readonly/>&nbsp;
								<a href="javascript:popupSearchNation('1')"><img src="/images/common/btn_search.gif"></a>
								<button type="button" class="AXButtonSmall Gray" onclick="removeCntryDue('1');">삭제</button>
							</td>
							<td colspan="2"  style="text-align:center;">
								<input type="text" name="tinNo" id="tinNo1" value="" class="AXInput W200" maxlength="30" />
							</td>
							<td style="text-align:center;">
								<fc:radio upperCd="717" id="unrptKnd1_0" name="unrptKnd1" cssClass="unselectableRadio" labelClass="labelNone" value="01" />
								<fc:radio upperCd="717" id="unrptKnd1_1" name="unrptKnd1" cssClass="unselectableRadio" labelClass="labelNone" value="02" />
								<fc:radio upperCd="717" id="unrptKnd1_2" name="unrptKnd1" cssClass="unselectableRadio" labelClass="labelNone" value="03" />
							</td>
						</tr>
						<tr>
							<td style="text-align:center;"><b>2</b></td>
							<td colspan="3">
								<input type="text" name="cntryCd2" id="cntryCd2" value="" class="AXInput W50" data-index="2" disabled/>&nbsp;
								<input type="text" name="cntryCdNm2" id="cntryCdNm2" value="" class="AXInput W100" readonly/>&nbsp;
								<a href="javascript:popupSearchNation('2')"><img src="/images/common/btn_search.gif"></a>
								<button type="button" class="AXButtonSmall Gray" onclick="removeCntryDue('2');">삭제</button>
							</td>
							<td colspan="2"  style="text-align:center;">
								<input type="text" name="tinNo2" id="tinNo2" value="" class="AXInput W200" maxlength="30" />
							</td>
							<td style="text-align:center;">
								<fc:radio upperCd="717" id="unrptKnd2_0" name="unrptKnd2" cssClass="unselectableRadio" labelClass="labelNone" value="01" />
								<fc:radio upperCd="717" id="unrptKnd2_1" name="unrptKnd2" cssClass="unselectableRadio" labelClass="labelNone" value="02" />
								<fc:radio upperCd="717" id="unrptKnd2_2" name="unrptKnd2" cssClass="unselectableRadio" labelClass="labelNone" value="03" />
							</td>
						</tr>
						<tr>
							<td style="text-align:center;"><b>3</b></td>
							<td colspan="3">
								<input type="text" name="cntryCd3" id="cntryCd3" value="" class="AXInput W50" data-index="3" disabled/>&nbsp;
								<input type="text" name="cntryCdNm3" id="cntryCdNm3" value="" class="AXInput W100" readonly/>&nbsp;
								<a href="javascript:popupSearchNation('3')"><img src="/images/common/btn_search.gif"></a>
								<button type="button" class="AXButtonSmall Gray" onclick="removeCntryDue('3');">삭제</button>
							</td>
							<td colspan="2"  style="text-align:center;">
								<input type="text" name="tinNo0" id="tinNo3" value="" class="AXInput W200" maxlength="30" />
							</td>
							<td style="text-align:center;">
								<fc:radio upperCd="717" id="unrptKnd3_0" name="unrptKnd3" cssClass="unselectableRadio" labelClass="labelNone" value="01" />
								<fc:radio upperCd="717" id="unrptKnd3_1" name="unrptKnd3" cssClass="unselectableRadio" labelClass="labelNone" value="02" />
								<fc:radio upperCd="717" id="unrptKnd3_2" name="unrptKnd3" cssClass="unselectableRadio" labelClass="labelNone" value="03" />
							</td>
						</tr>
						<tr>
							<td colspan="4" style="text-align:center;"><b>미제출 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시요.</b></td>
							<td colspan="3">
								<input type="text" name="unrptRsn" id="unrptRsn" value="" class="AXInput" style="width:80%" />
							</td>
						</tr>
					</tbody>
				</table>
			</div>
			
			
			
			<div class="subTitle">
				<ul><li class="txt">3. 대리인 정보</li></ul>
			</div>
			<table class="tableWrap">
				<colgroup>
					<col width="10%" /><col width="10%" /><col width="30%" /><col width="20%" /><col width="30%" />
				</colgroup>
				<tbody>
					<tr>
						<th style="text-align:center;" colspan="2">대리인명</th>
						<td>
							<input type="text" name="reprsntNm" id="reprsntNm" value="" class="AXInput W200" />
						</td>
						<th style="text-align:center;">대리인영문명</th>
						<td>
							<input type="text" name="reprsntEngNm" id="reprsntEngNm" value="" alphaOnly="true" class="AXInput W200" />
						</td>
					</tr>
					<tr>
						<th style="text-align:center;">영문성명</th>
						<th style="text-align:center;">성(Sur<br/>Name)</th>
						<td>
							<input type="text" name="reprsntLsNm" id="reprsntLsNm" value="" alphaOnly="true" class="AXInput W200" />
						</td>
						<th style="text-align:center;">명(Given<br/>Name)</th>
						<td>
							<input type="text" name="reprsntFsNm" id="reprsntFsNm" value="" alphaOnly="true" class="AXInput W200" />
						</td>
					</tr>
					
					<tr>
						<td colspan="5"><b>
						■ 본인은 본 확인서를 작성함에 있어 기재 내용에 오류 또는 허위가 없을을 확인하며, 기재 내용에 변경이 있을 경우 30일 이내에 귀사에 통지하겠습니다.<br/>
						■ 본인은 상황 변경이 있는 경우 본 확인서 작성 요청일로부터 90일 이내에 변경된 내용에 대한 본 확인서를 제출하겠습니다.<br/>
						■ 본인은 보고대상 금융계좌에 해당하는 경우 또는 본 서식에 요청된 정보가 제공되지 않을 경우 관련 법에 의해 개인정보 및 계좌(계약)관련 정보가 국세청<br/>
						에 보고되고 거주관할권 등에 제공될 수 있음을 충분히 설명듣고 이해하였습니다.</b>
						</td>
					</tr>
				</tbody>
			</table>
			<!-- //tableWrap -->
			<br/>
			<!-- /tableWrap -->
			<table class="tableWrap">
				<colgroup>
					<col width="100%" />
				</colgroup>
				<tbody>
					<tr>
						<td>
							<b>1. 고객 인적사항</b><br/>
							&nbsp;고객님의 성명, 생년월일, 거주지 주소, 전화번호를 기입해 주시기 바랍니다.<br/>
							<b>2. 해외 거주자 여부 확인</b><br/>
							&nbsp;(1) 가.에서 ①,②  중 하나에 표기한 고객님꼐서는 나.의 <b><u>영문 성명, 현재 거주지 주소(영문), 조세목적상 거주지 국가명</u></b>과 <b><u>납세자번호</u></b>를 작성해 주시기 바랍니다.<br/>
							&nbsp;(2) 납세자번호를 제출하지 못할 경우에는 미제출 사유를 선택하시기 바라며, 미제출 사유가 '미취득'인 경우에는 그 사유를 작성해 주시기 바랍니다.<br/>
							&nbsp;<b>단, 조세목적상 거주지가 미국인 경우에는 반드시 납세자번호(SSN(Social Security Number) 또는 ITIN(Individual Tax Identification Number))를 작성하셔야 합니다.</b><br/>
							<b>3. 본인 확인</b><br/>
							&nbsp;반드시 본인이 작성일 및 성명을 기재후 서명 또는 인감을 날인해 주시기 바랍니다.
						</td>
					</tr>
				</tbody>
			</table>
		</form>
	
	
		<div class="mt40" style="clear: both;"></div>
	</div>