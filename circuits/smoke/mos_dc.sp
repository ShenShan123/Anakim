* Five points per polarity at |Vds| = VDD/2. Orient probes for positive current.
.param rid=1
Vstep step 0 0
Eng ng 0 step 0 'vd'
Epg pg 0 step 0 '-vd'
Vdn 0 dn '-vd/2'
Vdp dp 0 '-vd/2'
${prefix}n dn ng 0 0 ${nmos} ${geometry}
${prefix}p dp pg 0 0 ${pmos} ${geometry}
.dc Vstep 0 1 0.25
.measure dc row_id param='rid'
.measure dc n0 find i(Vdn) at=0
.measure dc n1 find i(Vdn) at=0.25
.measure dc n2 find i(Vdn) at=0.5
.measure dc n3 find i(Vdn) at=0.75
.measure dc n4 find i(Vdn) at=1
.measure dc p0 find i(Vdp) at=0
.measure dc p1 find i(Vdp) at=0.25
.measure dc p2 find i(Vdp) at=0.5
.measure dc p3 find i(Vdp) at=0.75
.measure dc p4 find i(Vdp) at=1
.end
