* Analog Circuits SKY130, analogtobi_0785. See docs/source-audit.md.
.subckt gap_at_0785 ib1 ib2 vcont1 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
R1 vdd vout2 10k
R2 vdd vout1 10k
Q3 vout2 n12 ib2 external_npn
Q4 vout2 n12 ib1 external_npn
Q5 vout1 n13 ib1 external_npn
Q6 vout1 n13 ib2 external_npn
C7 vout2 n12 1p
C8 vout1 n13 1p
${prefix}9 vin1 vcont1 n12 vss ${nmos} ${width}
${prefix}10 vin2 vcont1 n12 vss ${nmos} ${mir}
${prefix}11 vin3 vcont1 n13 vss ${nmos} ${mir}
${prefix}12 vin4 vcont1 n13 vss ${nmos} ${mir}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0785
