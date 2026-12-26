* Adapted from Analog Circuits SKY130. analogtobi_2909, core. See docs/blocks.md.
.subckt blk_at_2909 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 n9 n14 ${pmos} ${mir}
${prefix}2 n11 vss n9 n14 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n11 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n11 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n8 vb1 vdd vdd ${pmos} ${mir}
R12 n12 vss 10k
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 vb1 n8 n12 vss ${nmos} ${width}
${prefix}15 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}16 n9 vclk2 n10 vss ${nmos} ${width}
C17 n10 vout1 1p
C18 n9 vss 1p
.ends blk_at_2909
