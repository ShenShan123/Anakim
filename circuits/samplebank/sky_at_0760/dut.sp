* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0760 ib1 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vin1 vout1 vss
Q1 n15 n15 n14 external_npn
Q2 n19 n19 n15 external_npn
Q3 n21 n12 n19 external_npn
Q4 vdd n17 n37 external_npn
Q5 n17 n17 n34 external_npn
Q6 vdd n13 n39 external_npn
Q7 n24 n24 n23 external_npn
Q8 vout1 vout1 n24 external_npn
Q9 n22 n32 vout1 external_npn
Q10 vdd n18 n28 external_npn
Q11 n18 n18 n25 external_npn
Q12 vdd n16 n30 external_npn
Q13 n47 n44 n49 external_npn
Q14 n42 n44 n50 external_npn
Q15 n55 n58 n51 external_npn
Q16 n58 n58 n52 external_npn
Q17 n48 n44 n53 external_npn
${prefix}18 n33 vclk3 vout1 vss ${nmos} ${width}
${prefix}19 vin1 vclk2 n33 vss ${nmos} ${width}
${prefix}20 n14 vb3 vss vss ${nmos} ${width}
${prefix}21 n34 vb2 vss vss ${nmos} ${width}
${prefix}22 n23 vb3 vss vss ${nmos} ${width}
${prefix}23 n25 vb2 vss vss ${nmos} ${width}
${prefix}24 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}25 n56 vclk1 n54 vss ${nmos} ${width}
${prefix}26 n57 vclk1 vss vss ${nmos} ${width}
${prefix}27 ib1 ib1 n47 vss ${nmos} ${width}
${prefix}28 n54 ib1 n55 vss ${nmos} ${width}
${prefix}29 n45 n56 n48 vss ${nmos} ${width}
${prefix}30 n43 n57 n48 vss ${nmos} ${width}
${prefix}31 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}32 n17 n34 n39 vdd ${pmos} ${mir}
${prefix}33 n40 n33 n13 vdd ${pmos} ${mir}
${prefix}34 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}35 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}36 n18 n25 n30 vdd ${pmos} ${mir}
${prefix}37 n31 n20 n16 vdd ${pmos} ${mir}
${prefix}38 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}39 n41 n41 vdd vdd ${pmos} ${mir}
${prefix}40 n42 n42 n41 vdd ${pmos} ${mir}
${prefix}41 vss n42 n46 vdd ${pmos} ${mir}
${prefix}42 n46 n41 vdd vdd ${pmos} ${mir}
${prefix}43 n45 n41 vdd vdd ${pmos} ${mir}
${prefix}44 n54 n46 n45 vdd ${pmos} ${mir}
${prefix}45 n43 n41 vdd vdd ${pmos} ${mir}
${prefix}46 n58 n46 n43 vdd ${pmos} ${mir}
R47 n19 n36 10k
R48 n35 n19 10k
R49 n35 n12 10k
R50 n37 n14 10k
R51 n21 n38 10k
R52 vout1 n27 10k
R53 n26 vout1 10k
R54 n26 n32 10k
R55 n28 n23 10k
R56 n22 n29 10k
R57 n49 vss 10k
R58 n50 vss 10k
R59 n51 vss 10k
R60 n52 vss 10k
R61 n53 vss 10k
C62 n20 n54 1p
C63 n19 n56 1p
C64 n57 vss 1p
Q65 vss n14 n36 external_pnp
Q66 n35 n21 vdd external_pnp
Q67 vss n17 n38 external_pnp
Q68 vss n17 n40 external_pnp
Q69 vss n23 n27 external_pnp
Q70 n26 n22 vdd external_pnp
Q71 vss n18 n29 external_pnp
Q72 vss n18 n31 external_pnp
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_0760
