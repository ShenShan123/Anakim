* Adapted from Analog Circuits SKY130. analogtobi_2668, clock. See docs/blocks.md.
.subckt blk_at_2668_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n14 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vss n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n10 vss vss ${nmos} ${width}
${prefix}9 n19 n10 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n20 vss ${nmos} ${width}
${prefix}11 vout1 n11 n19 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vdd n21 10k
R16 n12 vss 10k
${prefix}17 n12 n12 n21 vdd ${pmos} ${mir}
${prefix}18 vin1 n22 n13 vss ${nmos} ${width}
${prefix}19 n13 n23 n14 vss ${nmos} ${width}
C20 n14 vout1 1p
C21 n13 vss 1p
${prefix}22 vss n8 n22 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n22 vdd ${pmos} ${mir}
${prefix}26 vss n9 n23 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n23 vdd ${pmos} ${mir}
.ends blk_at_2668_clock
