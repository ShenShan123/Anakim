* Analog Circuits SKY130, analogtobi_0794. See docs/source-audit.md.
.subckt gap_at_0794 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
Q1 vout1 n13 n10 external_npn
Q2 vout1 n13 n9 external_npn
Q3 vout2 n16 n10 external_npn
Q4 vout2 n16 n9 external_npn
C5 n11 n14 1p
C6 n13 vout1 1p
C7 n13 vin1 1p
C8 n11 n17 1p
C9 n12 n15 1p
C10 n16 vout2 1p
C11 n16 vin2 1p
C12 n12 n18 1p
${prefix}13 n14 vclk2 vout1 vss ${nmos} ${width}
${prefix}14 n15 vclk2 vout2 vss ${nmos} ${mir}
${prefix}15 n11 vclk2 n13 vss ${nmos} ${mir}
${prefix}16 vin1 vclk1 n17 vss ${nmos} ${mir}
${prefix}17 n12 vclk2 n16 vss ${nmos} ${mir}
${prefix}18 vin2 vclk1 n18 vss ${nmos} ${mir}
${prefix}19 n14 vclk1 vss vss ${nmos} ${mir}
${prefix}20 n11 vclk1 vss vss ${nmos} ${mir}
${prefix}21 n17 vclk2 vss vss ${nmos} ${mir}
${prefix}22 n15 vclk1 vss vss ${nmos} ${mir}
${prefix}23 n12 vclk1 vss vss ${nmos} ${mir}
${prefix}24 n18 vclk2 vss vss ${nmos} ${mir}
R25 vdd vout1 10k
R26 vdd vout2 10k
R27 n10 vss 10k
R28 n9 vss 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0794
