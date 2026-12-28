package egovframework.konet.loginlog.mapper;

import java.util.List;
import java.util.Map;

import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

/** 로그인 이력 (2026-12-28) — SQL = sqlmap/mapper/LoginLog_SQL.xml. ★konet_vsweb · konet_vsapp 두 앱에 같은 파일 */
@Mapper("LoginLogMapper")
public interface LoginLogMapper {
	int insertLoginLog(Map<String, Object> p);
	int selectLoginLogReady();
	List<Map<String, Object>> selectLoginLog(Map<String, Object> p);
}
