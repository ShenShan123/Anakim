* Adapted from Analog Circuits SKY130. analogtobi_1111, core. See docs/blocks.md.
.subckt blk_at_1111 ib1 vb1 vcont1 vcont2 vcont3 vdd vout1 vout2 vss
${prefix}1 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vout1 n12 vdd ${pmos} ${mir}
${prefix}3 vout1 vout2 n12 vdd ${pmos} ${mir}
${prefix}4 n12 n10 vdd vdd ${pmos} ${mir}
R5 ib1 n10 10k
C6 vout2 n14 1p
C7 vout1 n13 1p
C8 n12 vss 1p
C9 n10 vss 1p
D10 vout2 vb1 external_d
.model external_d D is=1e-14 n=1 rs=1
D11 vout1 vb1 external_d
L12 n15 vss 1u
L13 n11 vss 1u
L14 vout2 n15 1u
L15 vout1 n11 1u
${prefix}16 n14 vcont3 vss vss ${nmos} ${width}
${prefix}17 n13 vcont1 vss vss ${nmos} ${width}
${prefix}18 n11 vcont2 n15 vss ${nmos} ${width}
.ends blk_at_1111
