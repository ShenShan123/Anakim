* Adapted from Analog Circuits SKY130. analogtobi_3317, clock. See docs/blocks.md.
.subckt blk_at_3317_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n8 n14 n11 vss ${nmos} ${width}
${prefix}3 n11 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n10 vss vss ${nmos} ${width}
${prefix}8 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 vdd n10 10k
${prefix}11 n15 n10 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n16 n12 vss ${nmos} ${width}
${prefix}16 n13 n17 n14 vss ${nmos} ${width}
${prefix}17 n13 n16 vss vss ${nmos} ${width}
${prefix}18 n12 n17 vss vss ${nmos} ${width}
C19 n14 vout1 1p
C20 n13 n12 1p
${prefix}21 vss n6 n16 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n16 vdd ${pmos} ${mir}
${prefix}25 vss n7 n17 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n17 vdd ${pmos} ${mir}
.ends blk_at_3317_clock
