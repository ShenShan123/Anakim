* Adapted from Analog Circuits SKY130. analogtobi_1182, core. See docs/blocks.md.
.subckt blk_at_1182 vb1 vb2 vb3 vb4 vb5 vcont1 vdd vout1 vout2 vss
${prefix}1 n15 vb5 vdd vdd ${pmos} ${mir}
L2 vdd wireL2 1u
RL2 wireL2 vout2 1
L3 n22 wireL3 1u
RL3 wireL3 n18 1
L4 vdd wireL4 1u
RL4 wireL4 vout1 1
L5 n23 wireL5 1u
RL5 wireL5 n10 1
L6 n21 wireL6 1u
RL6 wireL6 n20 1
L7 n19 wireL7 1u
RL7 wireL7 n11 1
L8 n15 wireL8 1u
RL8 wireL8 n21 1
L9 n15 wireL9 1u
RL9 wireL9 n20 1
L10 n15 wireL10 1u
RL10 wireL10 n19 1
L11 n15 wireL11 1u
RL11 wireL11 n11 1
C12 n16 n21 1p
C13 n17 n21 1p
C14 n13 n11 1p
C15 n12 n11 1p
C16 vcont1 n21 1p
C17 vcont1 n11 1p
C18 vcont1 n20 1p
C19 vcont1 n19 1p
${prefix}20 vout2 n18 vss vss ${nmos} ${width}
${prefix}21 n18 n21 vss vss ${nmos} ${width}
${prefix}22 vout1 n10 vss vss ${nmos} ${width}
${prefix}23 n10 n11 vss vss ${nmos} ${width}
${prefix}24 n21 n11 vss vss ${nmos} ${width}
${prefix}25 n11 n21 vss vss ${nmos} ${width}
${prefix}26 n19 n16 vss vss ${nmos} ${width}
${prefix}27 n20 n17 vss vss ${nmos} ${width}
${prefix}28 n20 n13 vss vss ${nmos} ${width}
${prefix}29 n19 n12 vss vss ${nmos} ${width}
${prefix}30 n20 n19 n14 n14 ${nmos} ${width}
${prefix}31 n19 n20 n14 n14 ${nmos} ${width}
R32 vdd n22 10k
R33 vdd n23 10k
R34 n16 vb4 10k
R35 n17 vb3 10k
R36 n13 vb2 10k
R37 n12 vb1 10k
.ends blk_at_1182
