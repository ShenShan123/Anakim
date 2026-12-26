* Adapted from Analog Circuits SKY130. analogtobi_0758, core. See docs/blocks.md.
.subckt blk_at_0758 ib1 ib2 ib3 vb1 vclk1 vdd vin1 vout1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 ib3 ib3 vdd vdd ${pmos} ${mir}
${prefix}3 n10 ib3 vdd vdd ${pmos} ${mir}
Q4 vdd n12 vout1 external_npn
Q5 n14 ib2 n11 external_npn
Q6 n12 vb1 n14 external_npn
Q7 n13 ib1 n11 external_npn
Q8 n10 vb1 n13 external_npn
Q9 vdd n17 ib2 external_npn
Q10 vdd n16 ib1 external_npn
C11 n17 vout1 1p
C12 n16 vss 1p
C13 n10 n15 1p
R14 vout1 vss 10k
R15 n11 vss 10k
R16 n15 n12 10k
${prefix}17 n17 vclk1 vout1 vss ${nmos} ${width}
${prefix}18 n16 vclk1 vin1 vss ${nmos} ${width}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_0758
