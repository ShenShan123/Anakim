* Analog Circuits SKY130, analogtobi_0764. See docs/source-audit.md.
.subckt gap_at_0764 ib1 vb1 vclk1 vclk2 vdd vin1 vout1 vout2 vss
${prefix}1 n13 vb1 n16 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n17 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
Q8 n13 vclk2 ib1 external_npn
Q9 n15 vclk1 ib1 external_npn
Q10 n11 vin1 n13 external_npn
Q11 n11 vin1 n15 external_npn
D12 vout2 n13 external_d
.model external_d D is=1e-14 n=1 rs=1
D13 n13 vout1 external_d
D14 n15 vout2 external_d
D15 vout1 n15 external_d
C16 vout2 vss 1p
C17 vout1 vss 1p
${prefix}18 vdd n11 n14 vss ${nmos} ${width}
R19 n14 vss 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0764
