* Analog Circuits SKY130, analogtobi_0786. See docs/source-audit.md.
.subckt gap_at_0786 ib1 ib2 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
Q1 vout1 n11 ib2 external_npn
Q2 vout1 n11 ib1 external_npn
Q3 vout2 n12 ib1 external_npn
Q4 vout2 n12 ib2 external_npn
R5 vdd vout1 10k
R6 vdd vout2 10k
C7 vout1 n11 1p
C8 vout2 n12 1p
${prefix}9 vin2 vcont1 n11 vss ${nmos} ${width}
${prefix}10 vin1 vcont2 n11 vss ${nmos} ${mir}
${prefix}11 vin2 vcont2 n12 vss ${nmos} ${mir}
${prefix}12 vin1 vcont1 n12 vss ${nmos} ${mir}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0786
