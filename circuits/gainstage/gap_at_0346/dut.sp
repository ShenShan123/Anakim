* Analog Circuits SKY130, analogtobi_0346. See docs/source-audit.md.
.subckt gap_at_0346 ib1 vdd vin1 vout1 vss
${prefix}1 n5 vout1 ib1 vss ${nmos} ${width}
${prefix}2 n6 vin1 ib1 vss ${nmos} ${width}
R3 vout1 vss 10k
C4 n6 vout1 1p
${prefix}5 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}7 n6 n5 vdd vdd ${pmos} ${mir}
.ends gap_at_0346
