* Analog Circuits SKY130, analogtobi_0784. See docs/source-audit.md.
.subckt gap_at_0784 iout2 vcont1 vcont2 vdd vin1 vin2 vout1 vss
${prefix}1 n12 vin2 vdd vdd ${pmos} ${width}
${prefix}2 iout2 vin2 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vin1 vdd vdd ${pmos} ${mir}
Q5 n11 n11 vss external_npn
Q6 n12 n12 n11 external_npn
Q7 n10 n11 vss external_npn
Q8 vout1 vcont2 n10 external_npn
Q9 iout2 vcont1 n10 external_npn
Q10 iout2 vcont2 n9 external_npn
Q11 vout1 vcont1 n9 external_npn
Q12 n9 n14 vss external_npn
Q13 n14 n14 vss external_npn
Q14 n13 n13 n14 external_npn
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0784
