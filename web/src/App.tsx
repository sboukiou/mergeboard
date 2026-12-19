import Container from '@mui/material/Container';
import Typography from '@mui/material/Typography';
import { HealthStatus } from './features/health/HealthStatus';

function App() {
  return (
    <Container sx={{ py: 4 }}>
      <Typography variant="h4" component="h1">
        Mergeboard
      </Typography>
      <HealthStatus />
    </Container>
  );
}

export default App;
