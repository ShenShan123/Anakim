* Adapted from Analog Circuits SKY130. analogtobi_3115, clock. See docs/blocks.md.
.subckt blk_at_3115_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}5 n17 n17 vss vss ${nmos} ${width}
${prefix}6 n15 vss n14 vss ${nmos} ${width}
${prefix}7 n13 n13 n14 vss ${nmos} ${width}
${prefix}8 n14 n10 vss vss ${nmos} ${width}
${prefix}9 vout1 n17 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vb1 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vss vss ${nmos} ${width}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n11 vdd vdd ${pmos} ${mir}
R16 vb1 n9 10k
${prefix}17 vin1 n18 n12 vss ${nmos} ${width}
${prefix}18 n12 n19 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
${prefix}21 vss n7 n18 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}25 vss n8 n19 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3115_clock
