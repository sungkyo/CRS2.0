package egovframework.ionsoft.co.kr.cmm.util;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.InputStream;
import java.io.StringReader;
import java.io.StringWriter;

import javax.servlet.http.HttpServletResponse;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;
import javax.xml.xpath.XPath;
import javax.xml.xpath.XPathConstants;
import javax.xml.xpath.XPathExpressionException;
import javax.xml.xpath.XPathFactory;

import org.apache.commons.io.IOUtils;
import org.dom4j.DocumentHelper;
import org.dom4j.io.OutputFormat;
import org.dom4j.io.XMLWriter;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.ModelAndViewDefiningException;
import org.w3c.dom.Document;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;
import org.xml.sax.InputSource;

import egovframework.ionsoft.co.kr.cmm.EgovFormBasedFileUtil;


/**
 * XML Utils
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.util
 * 파일명 : XMLUtils.java
 * 작성날짜 : 2016. 7. 20.
 * 처리업무 : 
 * 수정내용 : 
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.
 */
public class XMLUtils {
	/**
	 * Document 객체를 문자열로 변경
	 * @param 
	 * @return String
	 */
	public static String printXML(Document document) {
		String str = null;

		try {
			DOMSource domSource = new DOMSource(document);
			StringWriter writer = new StringWriter();
			StreamResult result = new StreamResult(writer);
			TransformerFactory transformerFactory = TransformerFactory.newInstance();
			Transformer transformer = transformerFactory.newTransformer();
			transformer.transform(domSource, result);
			str = writer.toString();
			str = str.replace("xmlns=\"\"", "");
			str = str.replace("xmlns:ftc=\"urn:oecd:ties:fatca:v1\"", "");
		} catch (Exception e) {
			e.printStackTrace();
		}

		return str;
	}
	
	/**
	 * Node 객체를 문자열로 변경
	 * @param 
	 * @return String
	 */
	public static String printXML(Node node) {
		String str = null;

		try {
			Transformer transformer = TransformerFactory.newInstance().newTransformer();
			transformer.setOutputProperty(OutputKeys.INDENT, "yes");
			StreamResult result = new StreamResult(new StringWriter());
			DOMSource source = new DOMSource(node);
			transformer.transform(source, result);
			str = result.getWriter().toString();
		} catch (Exception e) {
			e.printStackTrace();
		}

		return str;
	}

	/**
	 * FATCA XML 로딩
	 * @param 
	 * @return Node
	 */
	public static Node getFatcaElement(String elementName) {
		System.out.println("###TEST getFatcaElement in !! elementName = " +  elementName);
		DocumentBuilderFactory dbf = DocumentBuilderFactory.newInstance();
		dbf.setNamespaceAware(true);
		DocumentBuilder builder = null;
		InputStream is = null;
		Document document = null;
		Node node = null;
		System.out.println("###TEST getFatcaElement in step 01");
		try {
			builder = dbf.newDocumentBuilder();
			is = XMLUtils.class.getResourceAsStream("/dmation/report/fatca-element.xml");
			document = builder.parse(is);
			System.out.println("###TEST getFatcaElement in step 02 is =" + is + " :: builder111 = " + builder + "::: document = " + document);
			XPath xpath = XPathFactory.newInstance().newXPath();
			System.out.println("###TEST getFatcaElement in step 03 elementName = " + elementName);
			String expression = "/root/" + elementName;
			System.out.println("###TEST getFatcaElement in step 04 expression = " + expression);
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			System.out.println("###TEST getFatcaElement in step 05 document = " + document   +"     nodeList.leng="+nodeList.getLength());
			Node n0 = nodeList.item(0);
			System.out.println("###TEST getFatcaElement in step 06 n="+n0);
			for (int i=0; i<n0.getChildNodes().getLength(); i++) {
				System.out.println("###TEST getFatcaElement in step 02");
				System.out.println("###TEST getFatcaElement in step 03 i = " + i);
				Node n = n0.getChildNodes().item(i);
				
				if (n.getNodeType() == Node.ELEMENT_NODE) {
					System.out.println("###TEST getFatcaElement in step 07");
					node = n;
					break;
				}
			}
			System.out.println("###TEST getFatcaElement in step 08");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return node;
	}

	/**
	 * FATCA XML 문자열 로딩
	 * @param 
	 * @return Node
	 */
	public static String getFatcaElementText(String elementName) {
		DocumentBuilderFactory dbf = DocumentBuilderFactory.newInstance();
		dbf.setNamespaceAware(true);
		DocumentBuilder builder = null;
		InputStream is = null;
		Document document = null;
		Node node = null;

		try {
			builder = dbf.newDocumentBuilder();
			is = XMLUtils.class.getResourceAsStream("/dmation/report/fatca-element.xml");
			document = builder.parse(is);

			XPath xpath = XPathFactory.newInstance().newXPath();
			String expression = "/root/" + elementName;
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			node = nodeList.item(0);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return node.getTextContent();
	}
	
	/**
	 * CRS XML 문자열 로딩
	 * @param 
	 * @return Node
	 */
	public static String getCrsElementText(String elementName) {
		DocumentBuilderFactory dbf = DocumentBuilderFactory.newInstance();
		dbf.setNamespaceAware(true);
		DocumentBuilder builder = null;
		InputStream is = null;
		Document document = null;
		Node node = null;
		
		try {
			builder = dbf.newDocumentBuilder();
			is = XMLUtils.class.getResourceAsStream("/dmation/report/crs-element.xml");
			document = builder.parse(is);
			
			XPath xpath = XPathFactory.newInstance().newXPath();
			String expression = "/root/" + elementName;
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			node = nodeList.item(0);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return node.getTextContent();
	}
	
	/**
	 * XML formatting
	 * @param 
	 * @return String
	 */
	public static String formatXML(String input) {
		String str = null;
		try {
			org.dom4j.Document document = DocumentHelper.parseText(input);
			StringWriter sw = new StringWriter();
			OutputFormat format = OutputFormat.createPrettyPrint();
			format.setIndent(true);
			format.setIndentSize(1);
			format.setIndent("\t");
			XMLWriter xw = new XMLWriter(sw, format);
			xw.write(document);
			
			str = sw.toString();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return str;
	}
	
	/**
	 * XML 문서내부의 주석을 제거
	 * @param 
	 * @return Document
	 */
	public static Document removeAllComments(Document document) {
		XPath xpath = XPathFactory.newInstance().newXPath();
		try {
			String expression = "//comment()";
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			if (nodeList != null) {
				for (int i=0; i<nodeList.getLength(); i++) {
					Node commentNode = nodeList.item(i);
					commentNode.getParentNode().removeChild(commentNode);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return document;
	}

	/**
	 * xpath node 검색
	 * @param 
	 * @return Node
	 */
	public static Node getNode(Document document, String expression) {
		Node node = null;
		try {
			XPath xpath = XPathFactory.newInstance().newXPath();
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			
			if (nodeList != null && nodeList.getLength() > 0) {
				node = nodeList.item(0);
			}
		} catch (XPathExpressionException e) {
			e.printStackTrace();
		}
		return node;
	}
	
	/**
	 * xpath node 검색
	 * @param 
	 * @return Node
	 */
	public static Node getNode(Node element, String expression) {
		Node node = null;
		try {
			XPath xpath = XPathFactory.newInstance().newXPath();
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(element, XPathConstants.NODESET);
			
			if (nodeList != null && nodeList.getLength() > 0) {
				node = nodeList.item(0);
			}
		} catch (XPathExpressionException e) {
			e.printStackTrace();
		}
		return node;
	}
	
	public static void downloadXML(String filename, String xml, HttpServletResponse response) throws Exception {
		byte[] b = new byte[EgovFormBasedFileUtil.BUFFER_SIZE];
		
		response.setContentType("application/octet-stream");
		response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\";");
		response.setHeader("Content-Transfer-Encoding", "binary");
		response.setHeader("Pragma", "no-cache");
		response.setHeader("Expires", "0");

		BufferedInputStream fin = null;
		BufferedOutputStream outs = null;
		
		try {
			
			InputStream is1 = IOUtils.toInputStream(xml);
			
			fin = new BufferedInputStream(is1);
			outs = new BufferedOutputStream(response.getOutputStream());

			int read = 0;

			while ((read = fin.read(b)) != -1) {
				outs.write(b, 0, read);
			}
		} catch(Exception e) {
			e.printStackTrace();
			ModelAndView modelAndView = new ModelAndView("redirect:/utl/web/filenotfound.do");			
			throw new ModelAndViewDefiningException(modelAndView);
		}
		finally {
			if (outs != null) {
				try {	// 2012.11 KISA 보안조치
					outs.close();
				} catch (Exception ignore) {	
					// no-op
				}
			}
			if (fin != null) {
				try {	// 2012.11 KISA 보안조치
					fin.close();
				} catch (Exception ignore) {
					// no-op
				}
			}
		}
	}

	/**
	 * CRS XML 로딩
	 * @param 
	 * @return Node
	 */
	public static Node getCrsElement(String elementName) {
		DocumentBuilderFactory dbf = DocumentBuilderFactory.newInstance();
		dbf.setNamespaceAware(true);
		DocumentBuilder builder = null;
		InputStream is = null;
		Document document = null;
		Node node = null;

		try {
			System.out.println("###TEST07");
			System.out.println("###TEST07");
			System.out.println("###TEST07");
			builder = dbf.newDocumentBuilder();
			//builder = DocumentBuilderFactory.newInstance();
			is = XMLUtils.class.getResourceAsStream("/dmation/report/crs-element.xml");
		//	System.out.println("xpathDoc="+XMLUtils.class.getResourceAsStream("/dmation/report/crs-element.xml"));
		//	InputSource src =new InputSource();
		//	src.setCharacterStream(new StringReader("/dmation/report/crs-element.xml"));;
			System.out.println("###TEST08 is="+is);
			 
			document = builder.parse(is);
			//	System.out.println("###TEST08  document 1="+builder.parse(src));
			 
			System.out.println("###TEST08  document 2="+document);
		//	System.out.println("###TEST08  document 3="+builder.parse(XMLUtils.class.getResourceAsStream("C:/Projects/workspace2/hmc_crs/src/main/resources/dmation/report/crs-element.xml")));
			System.out.println("###TEST08");
//			Node rootNode = null;
//			NodeList nodeList0 = document.getChildNodes();
//			for (int i=0; i<nodeList0.getLength(); i++) {
//				System.out.println(nodeList0.item(i).getNodeName());
//				System.out.println(nodeList0.item(i).getNodeType());
//				if (nodeList0.item(i).getNodeType() == Node.ELEMENT_NODE && StringUtils.equals(nodeList0.item(i).getNodeName(), "root")) {
//					rootNode = nodeList0.item(i);
//					break;
//				}
//			}
//			rootNode.
//			NodeList childNodes = rootNode.getChildNodes();
//			for (int i=0; i<childNodes.getLength(); i++) {
//				System.out.println(childNodes.item(i).getNodeName() + "\t" + childNodes.item(i).getNodeType());
//			}
			

			XPath xpath = XPathFactory.newInstance().newXPath();
			System.out.println("xpath="+xpath);
			String expression = "/root/" + elementName;
			System.out.println("elementName="+elementName);
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
		//	NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			System.out.println("nodeList="+nodeList +"       nodeList.length="+nodeList.getLength());
			Node n0 = nodeList.item(0);
			System.out.println("###TEST09 n0 = " +  n0);
			System.out.println("###TEST09 n0 = " +  n0);
			System.out.println("###TEST09 n0 = " +  n0);//n=[AccountReportIndividual: null]
			
			
			for (int i=0; i<n0.getChildNodes().getLength(); i++) {
		
				Node n = n0.getChildNodes().item(i);
				
				System.out.println("###TEST10");
				System.out.println("###TEST10");
				System.out.println("###TEST10");
				if (n.getNodeType() == Node.ELEMENT_NODE) {
					node = n;
					break;
				}
				
			}
			
			System.out.println("node readed="+(node==null));
		} catch (Exception e) {
			e.printStackTrace();
			//throws e;
		}
		return node;
	}
}