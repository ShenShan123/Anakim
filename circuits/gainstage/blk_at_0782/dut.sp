* Adapted from Analog Circuits SKY130. analogtobi_0782, core. See docs/blocks.md.
.subckt blk_at_0782 ib1 ib2 ib3 vcm1 vcont1 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
Q1 ib2 n23 n17 external_npn
Q2 ib1 n23 n14 external_npn
Q3 n20 ib1 n18 external_npn
Q4 vout1 n22 n20 external_npn
Q5 n21 ib2 n18 external_npn
Q6 vout2 n22 n21 external_npn
Q7 n19 n19 n18 external_npn
Q8 n22 n22 n19 external_npn
${prefix}9 ib3 ib3 vdd vdd ${pmos} ${mir}
${prefix}10 vout1 ib3 vdd vdd ${pmos} ${mir}
${prefix}11 vout2 ib3 vdd vdd ${pmos} ${mir}
${prefix}12 n22 ib3 vdd vdd ${pmos} ${mir}
${prefix}13 n14 vin4 ib1 ib1 ${nmos} ${width}
${prefix}14 n14 vin2 ib1 ib1 ${nmos} ${width}
${prefix}15 n17 vin1 ib1 ib1 ${nmos} ${width}
${prefix}16 n17 vin3 ib1 ib1 ${nmos} ${width}
${prefix}17 n15 vcont1 ib2 vss ${nmos} ${width}
${prefix}18 n16 vcont1 ib1 vss ${nmos} ${width}
${prefix}19 n18 vcm1 vss vss ${nmos} ${width}
C20 vout1 n15 1p
C21 vout2 n16 1p
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_0782
