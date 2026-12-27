* Analog Circuits SKY130, analogtobi_0182. See docs/source-audit.md.
.subckt gap_at_0182 ib1 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb1 n11 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n9 vss ${nmos} ${width}
${prefix}3 n9 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n11 vin1 ib1 vss ${nmos} ${width}
R5 vout2 n8 10k
R6 n8 vout1 10k
R7 n11 n10 10k
C8 vdd n8 1p
C9 n10 n9 1p
${prefix}10 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vout2 n8 vdd vdd ${pmos} ${mir}
.ends gap_at_0182
