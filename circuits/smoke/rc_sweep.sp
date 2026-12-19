* Anakim - RC batch check
.PARAM rid=0 rval=1k cval=1p
VIN in 0 AC 1
R1 in out 'rval'
C1 out 0 'cval'
.DATA candidates rid rval cval
1  1k  1p
2  2k  1p
3  2k  2p
.ENDDATA
.AC DEC 20 1MEG 1G SWEEP DATA=candidates
.MEASURE AC row_id PARAM='rid'
.MEASURE AC mag100 FIND VM(out) AT=100MEG
.END
