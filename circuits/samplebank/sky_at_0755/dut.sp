* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0755 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
R1 n45 vout1 10k
R2 n40 n42 10k
R3 n44 n43 10k
R4 n43 vss 10k
R5 n39 vss 10k
R6 n36 vss 10k
R7 n50 vss 10k
R8 n49 vss 10k
R9 n48 vss 10k
R10 vdd n51 10k
R11 vdd n52 10k
R12 vdd n53 10k
R13 n14 vss 10k
R14 vdd n17 10k
R15 vdd n21 10k
R16 n46 vss 10k
R17 n46 vss 10k
R18 n29 vss 10k
R19 n29 vss 10k
R20 n24 vss 10k
R21 n20 n46 10k
R22 n12 n29 10k
R23 n13 n24 10k
R24 n15 n24 10k
R25 n19 n24 10k
R26 n22 n18 10k
R27 n10 n11 10k
Q28 n47 n39 vss external_npn
Q29 vdd n38 n39 external_npn
Q30 n38 n43 n50 external_npn
Q31 vdd n35 n36 external_npn
Q32 n38 n36 n49 external_npn
Q33 n35 n36 n48 external_npn
Q34 n42 n44 n43 external_npn
Q35 vout1 vout1 n42 external_npn
Q36 n41 n40 n42 external_npn
Q37 n41 n41 n40 external_npn
Q38 n41 n45 vout1 external_npn
Q39 vdd n41 n45 external_npn
Q40 n31 vb2 n14 external_npn
Q41 n33 n30 n32 external_npn
Q42 n32 n32 n20 external_npn
Q43 n30 n32 n12 external_npn
Q44 n28 vb2 n13 external_npn
Q45 n26 vb2 n15 external_npn
Q46 n23 vb2 n19 external_npn
Q47 vdd vin1 n23 external_npn
Q48 vdd vout1 n28 external_npn
Q49 n27 n28 n22 external_npn
Q50 n25 n23 n10 external_npn
Q51 vdd vb1 n16 external_npn
Q52 vss n47 n38 external_pnp
Q53 n41 vb3 n51 external_pnp
Q54 n47 vb3 n52 external_pnp
Q55 n37 vb3 n53 external_pnp
Q56 n27 vb1 n17 external_pnp
Q57 n26 n26 n11 external_pnp
Q58 n26 n26 n18 external_pnp
Q59 n25 vb1 n21 external_pnp
${prefix}60 n44 n47 n41 n41 ${pmos} ${mir}
${prefix}61 n38 vss n37 n37 ${pmos} ${mir}
${prefix}62 n35 n34 n37 n37 ${pmos} ${mir}
${prefix}63 n31 n31 n16 vdd ${pmos} ${mir}
${prefix}64 n33 n31 n25 vdd ${pmos} ${mir}
${prefix}65 n30 n31 n27 vdd ${pmos} ${mir}
${prefix}66 n34 vclk1 n33 vss ${nmos} ${width}
${prefix}67 n33 vclk2 vss vss ${nmos} ${width}
C68 vout1 n34 1p
C69 n47 n38 1p
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_0755
