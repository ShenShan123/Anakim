* Analog Circuits SKY130, analogtobi_0165. See docs/source-audit.md.
.subckt gap_at_0165 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n8 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 vin2 ib1 vss ${nmos} ${width}
${prefix}6 n7 vin1 ib1 vss ${nmos} ${width}
C7 vout1 vss 1p
C8 vout2 vss 1p
R9 vout2 vss 10k
R10 vout1 vss 10k
.ends gap_at_0165
