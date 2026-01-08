import { useState, useEffect } from 'react'
import './App.css'

function App() {
  const [health, setHealth] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)
  const [message, setMessage] = useState('')
  const [taskResponse, setTaskResponse] = useState(null)
  const [submitting, setSubmitting] = useState(false)

  useEffect(() => {
    checkHealth()
  }, [])

  const checkHealth = async () => {
    try {
      const response = await fetch('/api/v1/health')
      const data = await response.json()
      setHealth(data)
      setError(null)
    } catch (err) {
      setError('Failed to connect to SRE Agent API')
      console.error('Health check failed:', err)
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!message.trim()) return

    setSubmitting(true)
    setTaskResponse(null)
    setError(null)

    try {
      const response = await fetch('/api/v1/tasks', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: message,
          context: {},
        }),
      })

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`)
      }

      const data = await response.json()
      setTaskResponse(data)
      setMessage('')
    } catch (err) {
      setError(`Failed to create task: ${err.message}`)
      console.error('Task creation failed:', err)
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="app">
      <header className="app-header">
        <h1>Redis SRE Agent</h1>
        <p>AI-powered Redis troubleshooting and knowledge base</p>
      </header>

      <main className="app-main">
        <section className="health-section">
          <h2>System Status</h2>
          {loading ? (
            <p>Checking health...</p>
          ) : error && !health ? (
            <div className="error">
              <p>❌ {error}</p>
              <p className="help-text">
                Make sure the SRE Agent API is running on port 8000
              </p>
            </div>
          ) : health ? (
            <div className="health-status">
              <p>✅ API Status: {health.status || 'healthy'}</p>
              {health.version && <p>Version: {health.version}</p>}
            </div>
          ) : null}
        </section>

        <section className="query-section">
          <h2>Ask a Question</h2>
          <form onSubmit={handleSubmit} className="query-form">
            <textarea
              value={message}
              onChange={(e) => setMessage(e.target.value)}
              placeholder="Ask about Redis best practices, troubleshooting, or get help with your Redis instance..."
              rows={4}
              disabled={submitting || !health}
            />
            <button
              type="submit"
              disabled={submitting || !message.trim() || !health}
            >
              {submitting ? 'Submitting...' : 'Submit Query'}
            </button>
          </form>

          {error && health && (
            <div className="error">
              <p>❌ {error}</p>
            </div>
          )}

          {taskResponse && (
            <div className="task-response">
              <h3>Task Created</h3>
              <pre>{JSON.stringify(taskResponse, null, 2)}</pre>
              <p className="help-text">
                Task ID: {taskResponse.task_id || taskResponse.id}
                <br />
                Check the API or worker logs for the full response.
              </p>
            </div>
          )}
        </section>

        <section className="info-section">
          <h2>Features</h2>
          <ul>
            <li>🔍 <strong>Triage Mode</strong>: Analyze live Redis instances with metrics and diagnostics</li>
            <li>📚 <strong>Knowledge Mode</strong>: Search knowledge base for best practices and guidance</li>
            <li>🔗 <strong>API Integration</strong>: Connect to SRE Agent API at <code>/api/v1</code></li>
            <li>📊 <strong>Monitoring</strong>: View metrics, logs, and traces via Grafana</li>
          </ul>
        </section>

        <section className="links-section">
          <h2>Quick Links</h2>
          <div className="links">
            <a href="http://localhost:8000/docs" target="_blank" rel="noopener noreferrer">
              📖 Swagger UI (API Docs)
            </a>
            <a href="http://localhost:3001" target="_blank" rel="noopener noreferrer">
              📊 Grafana Dashboards
            </a>
            <a href="http://localhost:9090" target="_blank" rel="noopener noreferrer">
              📈 Prometheus Metrics
            </a>
          </div>
        </section>
      </main>
    </div>
  )
}

export default App






