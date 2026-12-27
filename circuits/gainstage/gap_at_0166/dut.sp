* Analog Circuits SKY130, analogtobi_0166. See docs/source-audit.md.
.subckt gap_at_0166 vdd vin1 vout1 vss
R1 vout1 vss 10k
C2 vout1 vss 1p
${prefix}3 n4 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}5 n4 n4 vdd vdd ${pmos} ${mir}
.ends gap_at_0166
