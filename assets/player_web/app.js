// ZenBuzzer Player Client — WebSocket-based buzzer interface

(function () {
  'use strict';

  // ─── State ──────────────────────────────────────────────

  let ws = null;
  let playerId = null;
  let teamName = '';
  let hasBuzzed = false;
  let currentRoundState = 'idle';

  // ─── DOM Elements ───────────────────────────────────────

  const joinScreen = document.getElementById('join-screen');
  const buzzerScreen = document.getElementById('buzzer-screen');
  const teamNameInput = document.getElementById('team-name-input');
  const charCount = document.getElementById('char-count');
  const joinBtn = document.getElementById('join-btn');
  const joinError = document.getElementById('join-error');

  const displayTeamName = document.getElementById('display-team-name');
  const displayRound = document.getElementById('display-round');
  const statusBadge = document.getElementById('status-badge');
  const statusText = document.getElementById('status-text');
  const timerDisplay = document.getElementById('timer-display');
  const timerValue = document.getElementById('timer-value');
  const buzzerBtn = document.getElementById('buzzer-btn');
  const rankDisplay = document.getElementById('rank-display');
  const rankValue = document.getElementById('rank-value');

  const editNameBtn = document.getElementById('edit-name-btn');
  const nameChangeModal = document.getElementById('name-change-modal');
  const newNameInput = document.getElementById('new-name-input');
  const nameChangeError = document.getElementById('name-change-error');
  const cancelNameChange = document.getElementById('cancel-name-change');
  const submitNameChange = document.getElementById('submit-name-change');
  const nameChangeStatus = document.getElementById('name-change-status');

  // ─── WebSocket Connection ───────────────────────────────

  function connect() {
    const protocol = location.protocol === 'https:' ? 'wss:' : 'ws:';
    const wsUrl = protocol + '//' + location.host + '/ws';

    ws = new WebSocket(wsUrl);

    ws.onopen = function () {
      console.log('[ZenBuzzer] Connected to server');
    };

    ws.onmessage = function (event) {
      try {
        const data = JSON.parse(event.data);
        handleMessage(data);
      } catch (e) {
        console.error('[ZenBuzzer] Failed to parse message:', e);
      }
    };

    ws.onclose = function () {
      console.log('[ZenBuzzer] Disconnected. Reconnecting in 2s...');
      setTimeout(connect, 2000);
    };

    ws.onerror = function () {
      ws.close();
    };
  }

  function send(data) {
    if (ws && ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify(data));
    }
  }

  // ─── Message Handling ───────────────────────────────────

  function handleMessage(data) {
    switch (data.type) {
      case 'state_update':
        displayRound.textContent = data.round || '1';
        updateRoundState(data.roundState || 'idle');
        if (data.timerRemaining !== undefined) {
          updateTimer(data.timerRemaining, data.timerRunning);
        }
        break;

      case 'join_response':
        handleJoinResponse(data);
        break;

      case 'buzz_confirm':
        handleBuzzConfirm(data);
        break;

      case 'round_state_change':
        displayRound.textContent = data.round || '1';
        updateRoundState(data.state || 'idle');
        break;

      case 'rank_update':
        // Update rankings display if needed
        break;

      case 'player_list_update':
        // Check if our name changed (name change approved)
        if (playerId && data.players) {
          const me = data.players.find(p => p.id === playerId);
          if (me && me.teamName !== teamName) {
            teamName = me.teamName;
            displayTeamName.textContent = teamName;
          }
        }
        break;

      case 'name_change_response':
        handleNameChangeResponse(data);
        break;

      case 'timer_update':
        updateTimer(data.remaining, data.running);
        break;

      case 'kicked':
        alert('You have been removed from the game.');
        location.reload();
        break;

      case 'error':
        console.warn('[ZenBuzzer] Error:', data.message);
        break;
    }
  }

  // ─── Join Flow ──────────────────────────────────────────

  teamNameInput.addEventListener('input', function () {
    const val = this.value;
    charCount.textContent = val.length + '/30';
    joinBtn.disabled = val.trim().length === 0;
    hideError(joinError);
  });

  teamNameInput.addEventListener('keydown', function (e) {
    if (e.key === 'Enter' && !joinBtn.disabled) {
      joinBtn.click();
    }
  });

  joinBtn.addEventListener('click', function () {
    const name = teamNameInput.value.trim();
    if (!name) return;

    joinBtn.disabled = true;
    joinBtn.textContent = 'Joining...';

    send({ type: 'join', teamName: name });
  });

  function handleJoinResponse(data) {
    if (data.success) {
      playerId = data.playerId;
      teamName = data.teamName;
      displayTeamName.textContent = teamName;
      displayRound.textContent = data.round || '1';
      updateRoundState(data.roundState || 'idle');
      showScreen(buzzerScreen);
    } else {
      showError(joinError, data.error || 'Failed to join.');
      joinBtn.disabled = false;
      joinBtn.textContent = 'Join Game';
    }
  }

  // ─── Buzzer ─────────────────────────────────────────────

  buzzerBtn.addEventListener('click', function () {
    if (hasBuzzed || currentRoundState !== 'open') return;

    send({ type: 'buzz' });

    // Vibrate
    if (navigator.vibrate) {
      navigator.vibrate(100);
    }
  });

  function handleBuzzConfirm(data) {
    hasBuzzed = true;
    buzzerBtn.disabled = true;
    buzzerBtn.classList.add('buzzed');
    buzzerBtn.querySelector('.buzzer-label').textContent = 'BUZZED!';
    
    rankValue.textContent = '#' + data.rank;
    rankDisplay.style.display = 'block';

    setStatus('buzzed', 'You buzzed! Rank: #' + data.rank);
  }

  // ─── Round State ────────────────────────────────────────

  function updateRoundState(newState) {
    currentRoundState = newState;

    switch (newState) {
      case 'idle':
        setStatus('idle', 'Waiting for round to start...');
        buzzerBtn.disabled = true;
        resetBuzzerButton();
        break;

      case 'open':
        if (!hasBuzzed) {
          setStatus('open', 'Round is OPEN — BUZZ NOW!');
          buzzerBtn.disabled = false;
          resetBuzzerButton();
          // Vibrate to alert
          if (navigator.vibrate) {
            navigator.vibrate([50, 50, 50]);
          }
        }
        break;

      case 'closed':
        setStatus('closed', 'Round is closed.');
        buzzerBtn.disabled = true;
        if (!hasBuzzed) {
          resetBuzzerButton();
        }
        // Reset for next round
        hasBuzzed = false;
        rankDisplay.style.display = 'none';
        break;
    }
  }

  function resetBuzzerButton() {
    if (!hasBuzzed) {
      buzzerBtn.classList.remove('buzzed');
      buzzerBtn.querySelector('.buzzer-label').textContent = 'BUZZ!';
    }
  }

  function setStatus(type, text) {
    statusBadge.className = 'status-badge status-' + type;
    statusText.textContent = text;
  }

  // ─── Timer ──────────────────────────────────────────────

  function updateTimer(remaining, running) {
    if (running && remaining > 0) {
      timerDisplay.style.display = 'block';
      const mins = Math.floor(remaining / 60);
      const secs = remaining % 60;
      timerValue.textContent = mins > 0
        ? mins + ':' + String(secs).padStart(2, '0')
        : secs + 's';
    } else if (remaining <= 0) {
      timerDisplay.style.display = 'block';
      timerValue.textContent = "Time's up!";
    } else {
      timerDisplay.style.display = 'none';
    }
  }

  // ─── Name Change ────────────────────────────────────────

  editNameBtn.addEventListener('click', function () {
    newNameInput.value = '';
    hideError(nameChangeError);
    nameChangeStatus.style.display = 'none';
    nameChangeModal.style.display = 'flex';
    newNameInput.focus();
  });

  cancelNameChange.addEventListener('click', function () {
    nameChangeModal.style.display = 'none';
  });

  nameChangeModal.addEventListener('click', function (e) {
    if (e.target === nameChangeModal) {
      nameChangeModal.style.display = 'none';
    }
  });

  submitNameChange.addEventListener('click', function () {
    const newName = newNameInput.value.trim();
    if (!newName) {
      showError(nameChangeError, 'Name cannot be empty.');
      return;
    }
    if (newName.length > 30) {
      showError(nameChangeError, 'Name must be 30 characters or less.');
      return;
    }

    send({ type: 'name_change_request', newName: newName });
    nameChangeStatus.textContent = 'Request sent — waiting for admin approval...';
    nameChangeStatus.style.display = 'block';
    submitNameChange.disabled = true;
  });

  function handleNameChangeResponse(data) {
    if (data.status === 'approved') {
      nameChangeStatus.textContent = '✓ Name change approved!';
      nameChangeStatus.style.color = 'var(--success)';
      setTimeout(() => { nameChangeModal.style.display = 'none'; }, 1500);
    } else if (data.status === 'denied') {
      nameChangeStatus.textContent = '✗ Name change denied by admin.';
      nameChangeStatus.style.color = 'var(--danger)';
    } else if (data.status === 'pending') {
      nameChangeStatus.textContent = 'Request sent — waiting for admin approval...';
      nameChangeStatus.style.color = 'var(--text-muted)';
    }
    nameChangeStatus.style.display = 'block';
    submitNameChange.disabled = false;
  }

  // ─── Utilities ──────────────────────────────────────────

  function showScreen(screen) {
    joinScreen.classList.remove('active');
    buzzerScreen.classList.remove('active');
    screen.classList.add('active');
  }

  function showError(el, msg) {
    el.textContent = msg;
    el.style.display = 'block';
  }

  function hideError(el) {
    el.style.display = 'none';
  }

  // ─── Init ───────────────────────────────────────────────

  connect();

})();
