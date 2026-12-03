package egovframework.konet.talk.mapper;

import java.util.List;
import java.util.Map;

import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

/** 카톡 업무 대장 (2026-12-03) — SQL = sqlmap/mapper/Talk_SQL.xml · 표 = docs/sql/20261203_talk.sql */
@Mapper("TalkMapper")
public interface TalkMapper {
	List<Map<String, Object>> selectTalkVendors(Map<String, Object> p);
	List<Map<String, Object>> selectTalkRooms(Map<String, Object> p);
	int insertTalkMsgs(Map<String, Object> p);
	Long selectTalkMaxSeq(Map<String, Object> p);
	int deleteTalkMsgsRange(Map<String, Object> p);
	int deleteTalkMsgs(Map<String, Object> p);
	List<Map<String, Object>> selectTalkMsgs(Map<String, Object> p);
	List<Map<String, Object>> selectTalkSenders(Map<String, Object> p);
	List<Map<String, Object>> selectTalkCaseList(Map<String, Object> p);
	Map<String, Object> selectTalkCaseOne(Map<String, Object> p);
	List<Map<String, Object>> selectTalkCaseMsgs(Map<String, Object> p);
	Map<String, Object> selectTalkMsgsHead(Map<String, Object> p);
	int insertTalkCase(Map<String, Object> p);
	int updateTalkCase(Map<String, Object> p);
	int deleteTalkCase(Map<String, Object> p);
	int updateTalkMsgLink(Map<String, Object> p);
	int updateTalkMsgUnlinkCase(Map<String, Object> p);
	Map<String, Object> selectTalkOpenCnt(Map<String, Object> p);
	/* 건 사진 (2026-12-03) — 표 = docs/sql/20261203_talk_photo.sql */
	int insertTalkPhoto(Map<String, Object> p);
	List<Map<String, Object>> selectTalkPhotoList(Map<String, Object> p);
	int selectTalkPhotoCnt(Map<String, Object> p);
	List<Map<String, Object>> selectTalkPhotoCnts(Map<String, Object> p);
	Map<String, Object> selectTalkPhotoImg(Map<String, Object> p);
	Map<String, Object> selectTalkPhotoThumb(Map<String, Object> p);
	int deleteTalkPhoto(Map<String, Object> p);
}
