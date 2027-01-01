package egovframework.konet.boxinfo.mapper;

import java.util.List;
import java.util.Map;

import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

/** 박스 기본 정보 (2027-01-01) — SQL = sqlmap/mapper/BoxInfo_SQL.xml · 표 = docs/sql/20270101_box_info.sql */
@Mapper("BoxInfoMapper")
public interface BoxInfoMapper {
	List<Map<String, Object>> selectBoxInfoList(Map<String, Object> p);
	Map<String, Object> selectBoxInfoOne(Map<String, Object> p);
	Map<String, Object> selectBoxInfoImg(Map<String, Object> p);
	int insertBoxInfo(Map<String, Object> p);
	int updateBoxInfo(Map<String, Object> p);
	int updateBoxInfoImg(Map<String, Object> p);
	int updateBoxInfoKey(Map<String, Object> p);
	int deleteBoxInfo(Map<String, Object> p);
	int insertBoxFormHist(Map<String, Object> p);
	List<Map<String, Object>> selectBoxFormHistList(Map<String, Object> p);
	Map<String, Object> selectBoxFormHistOne(Map<String, Object> p);
	int deleteBoxFormHist(Map<String, Object> p);
}
