const CHANNELS = [
    { name: "24 News", id: "1wECsnGZcfc" },
    { name: "Asianet News", id: "s0LLVQeMmtU" },
    { name: "Reporter TV", id: "nObUcHKZEGY" },
    { name: "Big TV", id: "AT0fo8Ty4jo" },
    { name: "Manorama News", id: "tgBTspqA5nY" },
    { name: "Mathrubhumi News", id: "YGEgelAiUf0" },
    { name: "Janam TV", id: "T9Ol2JHqKlM" },
    { name: "MediaOne TV", id: "-8d8-c0yvyU" },
    { name: "Kairali News", id: "yiiqRHY1Bl8" }
];

let players = {};
let playerStates = {}; // track visibility and mute state

function onYouTubeIframeAPIReady() {
    initGrid();
    initControls();
}

function initGrid() {
    const grid = document.getElementById('video-grid');
    const channelList = document.getElementById('channel-list');
    
    grid.innerHTML = '';
    channelList.innerHTML = '';

    CHANNELS.forEach((channel, index) => {
        // Create Grid Item
        const gridItem = document.createElement('div');
        gridItem.className = 'grid-item';
        gridItem.id = `player-container-${index}`;
        const playerDiv = document.createElement('div');
        playerDiv.id = `player-${index}`;
        gridItem.appendChild(playerDiv);
        grid.appendChild(gridItem);

        // Create Channel List Item
        const listItem = document.createElement('div');
        listItem.className = 'channel-item';
        listItem.id = `list-item-${index}`;
        listItem.innerHTML = `
            <div class="channel-info">
                <div class="channel-icon">${index + 1}</div>
                <span class="channel-name">${channel.name}</span>
            </div>
            <div class="channel-controls">
                <button class="icon-btn volume-btn" id="vol-${index}" title="Toggle Mute">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon><path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"></path></svg>
                </button>
                <button class="icon-btn visibility-btn active" id="vis-${index}" title="Toggle Visibility">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                </button>
            </div>
        `;
        channelList.appendChild(listItem);

        // Initialize Player State
        playerStates[index] = {
            muted: true,
            visible: true
        };

        // Initialize YT Player
        players[index] = new YT.Player(`player-${index}`, {
            height: '100%',
            width: '100%',
            videoId: channel.id,
            playerVars: {
                autoplay: 1,
                mute: 1,
                controls: 0,
                modestbranding: 1,
                rel: 0,
                showinfo: 0,
                iv_load_policy: 3
            },
            events: {
                onReady: (event) => {
                    event.target.playVideo();
                }
            }
        });

        // Add Listeners
        document.getElementById(`vol-${index}`).addEventListener('click', () => toggleMute(index));
        document.getElementById(`vis-${index}`).addEventListener('click', () => toggleVisibility(index));
    });
}

function toggleMute(index) {
    const player = players[index];
    const btn = document.getElementById(`vol-${index}`);
    
    if (playerStates[index].muted) {
        // Unmute this one, mute others (Focus mode)
        Object.keys(players).forEach(idx => {
            players[idx].mute();
            playerStates[idx].muted = true;
            document.getElementById(`vol-${idx}`).classList.remove('active');
        });
        
        player.unMute();
        playerStates[index].muted = false;
        btn.classList.add('active');
    } else {
        player.mute();
        playerStates[index].muted = true;
        btn.classList.remove('active');
    }
}

function toggleVisibility(index) {
    const gridItem = document.getElementById(`player-container-${index}`);
    const btn = document.getElementById(`vis-${index}`);
    
    if (playerStates[index].visible) {
        gridItem.classList.add('hidden');
        btn.classList.remove('active');
        playerStates[index].visible = false;
    } else {
        gridItem.classList.remove('hidden');
        btn.classList.add('active');
        playerStates[index].visible = true;
    }
    updateGridStats();
}

function initControls() {
    const panel = document.getElementById('control-panel');
    const toggleBtn = document.getElementById('toggle-panel');
    
    toggleBtn.addEventListener('click', () => {
        panel.classList.toggle('collapsed');
    });

    document.getElementById('mute-all').addEventListener('click', () => {
        CHANNELS.forEach((_, index) => {
            players[index].mute();
            playerStates[index].muted = true;
            document.getElementById(`vol-${index}`).classList.remove('active');
        });
    });

    document.getElementById('unmute-all').addEventListener('click', () => {
        // Unmuting all might be chaotic, but let's allow it
        CHANNELS.forEach((_, index) => {
            players[index].unMute();
            playerStates[index].muted = false;
            document.getElementById(`vol-${index}`).classList.add('active');
        });
    });

    document.getElementById('show-all').addEventListener('click', () => {
        CHANNELS.forEach((_, index) => {
            document.getElementById(`player-container-${index}`).classList.remove('hidden');
            document.getElementById(`vis-${index}`).classList.add('active');
            playerStates[index].visible = true;
        });
        updateGridStats();
    });

    document.getElementById('hide-all').addEventListener('click', () => {
        CHANNELS.forEach((_, index) => {
            document.getElementById(`player-container-${index}`).classList.add('hidden');
            document.getElementById(`vis-${index}`).classList.remove('active');
            playerStates[index].visible = false;
        });
        updateGridStats();
    });
}

function updateGridStats() {
    const activeCount = Object.values(playerStates).filter(s => s.visible).length;
    document.getElementById('active-count').innerText = `${activeCount} Channels Active`;
}
