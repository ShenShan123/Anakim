* Adapted from Analog Circuits SKY130. analogtobi_2676, clock. See docs/blocks.md.
.subckt blk_at_2676_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n14 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vss n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 vb2 vss vss ${nmos} ${width}
${prefix}9 n19 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n20 vss ${nmos} ${width}
${prefix}11 vout1 n11 n19 vss ${nmos} ${width}
${prefix}12 n21 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n21 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n22 n13 vss ${nmos} ${width}
${prefix}18 n13 n23 n14 vss ${nmos} ${width}
C19 n14 vout1 1p
C20 n13 vss 1p
${prefix}21 vss n9 n22 vss ${nmos} ${width}
${prefix}22 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n9 n22 vdd ${pmos} ${mir}
${prefix}25 vss n10 n23 vss ${nmos} ${width}
${prefix}26 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n10 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n10 n23 vdd ${pmos} ${mir}
.ends blk_at_2676_clock
