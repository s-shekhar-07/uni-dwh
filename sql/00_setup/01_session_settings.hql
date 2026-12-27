SET hive.support.concurrency=true;
SET hive.txn.manager=org.apache.hadoop.hive.ql.lockmgr.DbTxnManager;
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.exec.max.dynamic.partitions=2000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.vectorized.execution.enabled=true;
SET hive.cbo.enable=true;
SET hive.stats.autogather=true;
SET hive.auto.convert.join=true;
SET hive.exec.parallel=true;
SET hive.resultset.use.unique.column.names=false;
 
CREATE TEMPORARY MACRO make_key(s STRING)
    CAST(conv(substr(md5(s), 1, 15), 16, 10) AS BIGINT);
SET hive.vectorized.execution.ptf.enabled=false;
